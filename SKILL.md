---
name: hpc-vasp-workflow
description: "BSCC ParaCloud HPC VASP calculation workflow via ASE. Complete pipeline: SSH connect, queue check, workdir creation, file staging, sbatch submission, job monitoring, and result collection. Use when user wants to submit VASP calculations (single-point, geometry optimization, DOS, Bader, frequency, MD, cell optimization) on the BSCC cluster, run structure optimizations, batch submit jobs, monitor SLURM jobs, or collect calculation results from the HPC server."
---

# BSCC HPC VASP Workflow

Complete workflow for running ASE-driven VASP calculations on BSCC (Beijing Super Cloud Computing Center) ParaCloud cluster.

## Connection

SSH alias `bscc` is pre-configured in `~/.ssh/config`:

```bash
ssh bscc
```

Private key: `~/.ssh/id_ecdsa`
Server specs: `ln134.para.bscc`, home `/public1/home/scb0540`

## Reference Files

- **Server config details**: See [references/config.md](references/config.md) for full paths, SLURM params, VASP environment
- **ase_vasp API details**: See [references/ase_vasp_api.md](references/ase_vasp_api.md) for VaspCalc parameters

## Workflow Steps

Execute these steps in order via `ssh bscc "<command>"` for each remote operation.

### Step 1: Check Current Queue

```bash
ssh bscc "squeue -u scb0540"
```

Report: total running jobs, partition, job names, running times.

### Step 2: Prepare Work Directory

User provides: structure file path (*.vasp), job type, and optional parameter overrides.

Create work directory and stage files:

```bash
# Create work directory
ssh bscc "mkdir -p /public1/home/scb0540/<work_dir>"

# Copy structure file
ssh bscc "cp <source.vasp> /public1/home/scb0540/<work_dir>/"
```

**Submission script and Python runner**: Write directly to the work directory via heredoc, do NOT copy from `/public1/home/scb0540/script/ase/`. The templates in `assets/` are the authoritative source — customize them with the user's parameters and write the final version directly to the server.

**Submission script selection:**
- `sub_ase_std.sh` -> uses `vasp_std`, supports any K-point grid
- `sub_ase_gam.sh` -> uses `vasp_gam`, ONLY for single gamma point (KSPACING or 1x1x1)

Both scripts activate `ase_vasp_env` via:
```bash
source /public1/home/scb0540/software-scb0540/mambaforge/etc/profile.d/conda.sh
conda activate ase_vasp_env
```

### Step 3: Write Customized Python Script (User Parameters)

**CRITICAL**: Always accept and apply the user's specific parameter requirements. When the user says "把 encut 改为 500" or "改用 PBE+U" or "KSPACING 改成 0.2", generate the complete Python script with those parameters embedded.

**Approach**: Do NOT use sed for parameter changes — it's fragile. Instead, write the entire `ase_gopt.py` file via heredoc with the user's exact parameter values. Use the template from `assets/ase_gopt.py` and modify the specific sections:

1. Read the user's requested changes
2. Generate a customized version of `ase_gopt.py` with those parameters
3. Write it to the server work directory via `ssh bscc "cat > ... << 'EOF' ... EOF"`

**Selective Dynamics auto-detection**: The template now includes logic to detect existing constraints in the structure. If the `.vasp` file contains `Selective dynamics` and atom-level `T/F` flags, `fix_atoms` is automatically skipped. This avoids overwriting user-defined constraints.

Key parameters the user may want to customize:
- `job_type`: `single_point`, `geometry_opt`, `cell_opt`, `cell_opt_7`, `dos`, `bader`, `freq`, `md`
- `parameters_dict`: `encut`, `kspacing`, `ispin`, `nsw`, `isif`, `ediffg`, `lreal`, `ismear`, `sigma`, `algo`, `ivdw`, `ldau*` (PBE+U), etc.
- `fix_atoms` interval: z-range in fractional coordinates for slab models (None = no fixing). **Note**: The template auto-detects existing Selective Dynamics constraints — if the .vasp file already has `T/F` flags, `fix_atoms` is automatically skipped.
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
ssh bscc "grep 'python' /public1/home/scb0540/<work_dir>/sub_ase_std.sh"
```

If mismatch, update with sed:

```bash
ssh bscc "sed -i 's/python .*/python ase_gopt.py/' /public1/home/scb0540/<work_dir>/sub_ase_std.sh"
```

### Step 5: Customize SLURM Job Name

The submission scripts (`sub_ase_std.sh` / `sub_ase_gam.sh`) have a placeholder `#SBATCH -J ase_calc`. **ALWAYS** customize `-J` to a meaningful name before submitting, so the job is distinguishable in `squeue`:

```bash
ssh bscc "sed -i 's/^#SBATCH -J .*/#SBATCH -J RuSnZnH_gopt/' /public1/home/scb0540/<work_dir>/sub_ase_std.sh"
```

Naming convention: `<system>_<task>`, e.g. `RuSnZnH_gopt`, `Pt_single_point`, `FeN4_dos`, `alloy_cell_opt`.

### Step 6: Submit Job

```bash
ssh bscc "cd /public1/home/scb0540/<work_dir> && sbatch sub_ase_std.sh"
```

Capture the returned JOBID.

### Step 7: Monitor Job Status

```bash
# Check specific job
ssh bscc "squeue -j <JOBID>"

# Check all user jobs
ssh bscc "squeue -u scb0540"
```

Report status to user: PENDING (PD) or RUNNING (R).

### Step 8: Collect Results When Complete

When job completes (disappears from `squeue`):

```bash
# Check if done marker exists
ssh bscc "ls /public1/home/scb0540/<work_dir>/done"

# List all result files
ssh bscc "ls -la /public1/home/scb0540/<work_dir>/"

# Read vasprun.xml for final energy (if needed)
ssh bscc "grep '<i name=\"e_fr_energy\">' /public1/home/scb0540/<work_dir>/vasprun.xml | tail -1"
```

**CRITICAL — File Cleanup Policy (see below)**: DO NOT delete any files by default. Only clean up when user explicitly asks.

### Step 9: Error Handling

If job fails:
```bash
ssh bscc "cat /public1/home/scb0540/<work_dir>/slurm-<JOBID>.out | tail -50"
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
- Always execute cleanup via `ssh bscc "rm /public1/home/scb0540/<work_dir>/<filename>"` one file at a time, or with explicit file list

**Note**: The `ase_gopt.py` template contains built-in cleanup code that deletes files. This should be kept as-is — the cleanup only triggers if the user explicitly asks you to insert or enable that code in the generated Python script. By default, write the Python script with the cleanup block present but it will only affect files that exist (it uses `os.path.exists` checks). The key principle: the user's explicit cleanup instructions always take priority over any automated behavior.
