# Cluster Configuration Reference

> Replace all `<YOUR_*>` placeholders below with your own cluster settings before use.

## SSH Connection

| Field | Value |
|-------|-------|
| Alias | Set in `~/.ssh/config` (e.g., `mycluster`) |
| Host | `<YOUR_CLUSTER_HOST>` |
| Port | `<YOUR_PORT>` (typically 22) |
| User | `<YOUR_USERNAME>` |
| Key | `<YOUR_SSH_KEY_PATH>` |
| Cluster | Your HPC cluster name |

## SLURM Default Parameters

| Parameter | Value |
|-----------|-------|
| Partition | `<YOUR_PARTITION>` |
| Nodes | 1 |
| Cores | 64 |
| Job name prefix | `sub_ase.` |

## Conda Environments

**Cluster network constraints** (may vary by cluster):
- OS: CentOS 7, GLIBC 2.17
- Only conda `defaults` channel may be reachable
- conda-forge may be blocked by proxy
- PyPI bandwidth may be limited
- Domestic mirrors may be unreachable

**Creating a new env**: Due to network constraints and GLIBC version requirements, `conda create --clone <existing_env>` may be the only viable approach.

### Activation in Submission Scripts

```bash
source <YOUR_MODULES_PATH>/module.sh
source <YOUR_MODULES_PATH>/other/module.sh
source activate <YOUR_CONDA_ENV>
module load <YOUR_VASP_MODULE>
export VASP_PP_PATH="<YOUR_VASP_PP_PATH>"
```

## Key File Paths

| File | Path |
|------|------|
| Submission script (std) | `<YOUR_SCRIPT_DIR>/sub_ase_std.sh` |
| Submission script (gam) | `<YOUR_SCRIPT_DIR>/sub_ase_gam.sh` |
| Python runner template | `<YOUR_SCRIPT_DIR>/ase_gopt.py` |
| ase_vasp package | Installed in conda env. Import as `from ase_vasp import VaspCalc` |
| VASP binary (std) | `vasp_std` (loaded via module) |
| VASP binary (gam) | `vasp_gam` (loaded via module) |
| Pseudopotentials | `<YOUR_VASP_PP_PATH>/` |

## SLURM Quick Reference

```bash
squeue -u <username>         # Check all jobs
squeue -j <JOBID>            # Check specific job
sbatch <script>              # Submit job
scancel <JOBID>              # Cancel job
sacct -j <JOBID>             # Job accounting info
```

## File Cleanup Policy

- **Default**: Do NOT delete any files after job completion. All output files are preserved.
- **On request only**: Only clean up when user explicitly asks, following their exact instructions.
- **Template behavior**: The `ase_gopt.py` template's cleanup block is commented out by default.
