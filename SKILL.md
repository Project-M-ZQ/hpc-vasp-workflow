---
name: hpc-vasp-workflow
description: "HPC VASP calculation workflow via ASE. Complete pipeline: SSH connect, queue check, workdir creation, file staging, sbatch submission, job monitoring, and result collection. Use when user wants to submit VASP calculations (single-point, geometry optimization, DOS, Bader, frequency, MD, cell optimization) on an HPC cluster, run structure optimizations, batch submit jobs, monitor SLURM jobs, or collect calculation results from the HPC server."
---

# HPC VASP Workflow

Complete workflow for running ASE-driven VASP calculations on HPC clusters with SLURM.

> Replace all `<YOUR_*>` placeholders in this document and referenced files with your own cluster settings.

## Connection

Configure SSH alias in `~/.ssh/config`:

```bash
Host mycluster
    HostName <YOUR_CLUSTER_HOST>
    User <YOUR_USERNAME>
    Port <YOUR_PORT>
    IdentityFile <YOUR_SSH_KEY_PATH>
```

Then connect:

```bash
ssh mycluster
```

## Reference Files

- **Server config details**: See [references/config.md](references/config.md) for full paths, SLURM params, VASP environment
- **ase_vasp API details**: See [references/ase_vasp_api.md](references/ase_vasp_api.md) for VaspCalc parameters

## Prerequisites

Before using this workflow, customize `assets/sub_ase_std.sh` and `assets/sub_ase_gam.sh` with your cluster's:
- Partition name
- Module paths
- Conda environment name
- VASP module
- VASP_PP_PATH

Then upload these scripts to your cluster's `<YOUR_SCRIPT_DIR>`.

## Workflow Steps

Execute these steps in order via `ssh <alias> "<command>"` for each remote operation.

### Step 1: Check Current Queue

```bash
ssh <alias> "squeue -u $(whoami)"
```

Report: total running jobs, partition, job names, running times.

### Step 2: Prepare Work Directory

User provides: structure file path (*.vasp), job type, and optional parameter overrides.

Create work directory and stage files:

```bash
# Create work directory
ssh <alias> "mkdir -p <YOUR_WORK_BASE>/<work_dir>"

# Copy structure file
ssh <alias> "cp <source.vasp> <YOUR_WORK_BASE>/<work_dir>/"

# Copy submission script (choose std or gam based on K-points)
ssh <alias> "cp <YOUR_SCRIPT_DIR>/sub_ase_std.sh <YOUR_WORK_BASE>/<work_dir>/"
ssh <alias> "cp <YOUR_SCRIPT_DIR>/sub_ase_gam.sh <YOUR_WORK_BASE>/<work_dir>/"

# Copy Python runner script
ssh <alias> "cp <YOUR_SCRIPT_DIR>/ase_gopt.py <YOUR_WORK_BASE>/<work_dir>/"
```

**Submission script selection:**
- `sub_ase_std.sh` -> uses `vasp_std`, supports any K-point grid
- `sub_ase_gam.sh` -> uses `vasp_gam`, ONLY for single gamma point (KSPACING or 1x1x1)

### Step 3: Customize Python Script (User Parameters)

**CRITICAL**: Always accept and apply the user's specific parameter requirements. When the user says "把 encut 改为 500" or "改用 PBE+U" or "KSPACING 改成 0.2", generate the complete Python script with those parameters embedded.

**Approach**: Do NOT use sed for parameter changes — it's fragile. Instead, write the entire `ase_gopt.py` file via heredoc with the user's exact parameter values. Use the template from `assets/ase_gopt.py` and modify the specific sections:

1. Read the user's requested changes
2. Generate a customized version of `ase_gopt.py` with those parameters
3. Write it to the server work directory via `ssh <alias> "cat > ... << 'EOF' ... EOF"`

Key parameters the user may want to customize:
- `job_type`: `single_point`, `geometry_opt`, `cell_opt`, `cell_opt_7`, `dos`, `bader`, `freq`, `md`
- `parameters_dict`: `encut`, `kspacing`, `ispin`, `nsw`, `isif`, `ediffg`, `lreal`, `ismear`, `sigma`, `algo`, `ivdw`, `ldau*` (PBE+U), etc.
- `fix_atoms` interval: z-range in fractional coordinates for slab models (None = no fixing)
- If user specifies no parameters at all, use defaults from the template

**Parameter autofill rules** (inherited from VaspCalc defaults, applied when user doesn't explicitly set):
- `geometry_opt`: nsw=300 if not specified
- `cell_opt`: isif=3, nsw=60
- `cell_opt_7`: isif=7, nsw=20
- `dos`: ediff=1e-7, lorbit=11, nedos=1000
- `bader`: lwave=True, lcharg=True, laechg=True
- `freq`: ibrion=5, potim=0.015, nfree=2
- `md`: ibrion/ediffg/isif deleted, nsw=500, smass=0, mdalgo=2

**Example**: User says "encut=500, kspacing=0.2, geometry_opt"
→ Generate ase_gopt.py with `{"encut": 500, "kspacing": 0.2}` in parameters_dict, job_type=`geometry_opt`, all other defaults as-is

### Step 4: Check Python Script Name in Submission Script

Ensure the Python filename in `sub_ase_*.sh` matches the actual script name:

```bash
ssh <alias> "grep 'python' <YOUR_WORK_BASE>/<work_dir>/sub_ase_std.sh"
```

If mismatch, update with sed:

```bash
ssh <alias> "sed -i 's/python .*/python ase_gopt.py/' <YOUR_WORK_BASE>/<work_dir>/sub_ase_std.sh"
```

### Step 5: Submit Job

```bash
ssh <alias> "cd <YOUR_WORK_BASE>/<work_dir> && sbatch sub_ase_std.sh"
```

Capture the returned JOBID.

### Step 6: Monitor Job Status

```bash
# Check specific job
ssh <alias> "squeue -j <JOBID>"

# Check all user jobs
ssh <alias> "squeue -u $(whoami)"
```

Report status to user: PENDING (PD) or RUNNING (R).

### Step 7: Collect Results When Complete

When job completes (disappears from `squeue`):

```bash
# Check if done marker exists
ssh <alias> "ls <YOUR_WORK_BASE>/<work_dir>/done"

# List all result files
ssh <alias> "ls -la <YOUR_WORK_BASE>/<work_dir>/"

# Read vasprun.xml for final energy (if needed)
ssh <alias> "grep '<i name=\"e_fr_energy\">' <YOUR_WORK_BASE>/<work_dir>/vasprun.xml | tail -1"
```

**CRITICAL — File Cleanup Policy (see below)**: DO NOT delete any files by default. Only clean up when user explicitly asks.

### Step 8: Error Handling

If job fails:
```bash
ssh <alias> "cat <YOUR_WORK_BASE>/<work_dir>/slurm-<JOBID>.out | tail -50"
```

Common issues:
- Missing POTCAR -> check VASP_PP_PATH
- K-point error -> switch to std/gam appropriately
- Memory/disk -> check node resources

---

## File Cleanup Policy

**Default behavior**: DO NOT delete any calculation files after job completion. All output files (OUTCAR, DOSCAR, EIGENVAL, WAVECAR, CHGCAR, XDATCAR, etc.) are preserved by default.

**When to clean up**: Only when the user explicitly asks, e.g.:
- "删除不必要的文件" / "清理一下多余文件" / "clean up"
- "删掉 WAVECAR 和 CHGCAR"
- The user specifies exactly which files to remove

**When cleaning up, follow the user's instructions precisely**:
- If the user says "删除多余文件", ask which files they consider "unnecessary" before deleting — do NOT assume. Typical candidates: `DOSCAR`, `EIGENVAL`, `IBZKPT`, `POTCAR`, `XDATCAR`, `OUTCAR`, `PCDAT`, `WAVECAR`, `CHGCAR`
- If the user specifies a list (e.g., "删掉 WAVECAR 和 CHGCAR"), delete only those files
- Always execute cleanup via `ssh <alias> "rm <YOUR_WORK_BASE>/<work_dir>/<filename>"` one file at a time, or with explicit file list

**Note**: The `ase_gopt.py` template contains built-in cleanup code that deletes files. This should be kept as-is — the cleanup only triggers if the user explicitly asks you to insert or enable that code in the generated Python script. By default, write the Python script with the cleanup block present but it will only affect files that exist (it uses `os.path.exists` checks). The key principle: the user's explicit cleanup instructions always take priority over any automated behavior.
