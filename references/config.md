# BSCC Server Configuration Reference

## SSH Connection

| Field | Value |
|-------|-------|
| Alias | `bscc` |
| Host | `ssh.cn-zhongwei-1-v6.paracloud.com` |
| Port | 22 |
| User | `scb0540@BSCC-A6` |
| Key | `~/.ssh/id_ecdsa` (ECDSA) |
| Cluster | BSCC ParaCloud (北京超级云计算中心) |
| Login Node | `ln134.para.bscc` |
| Home Dir | `/public1/home/scb0540` |

## SLURM Default Parameters

| Parameter | Value |
|-----------|-------|
| Partition | `amd_256` |
| Nodes | 1 |
| Cores | 64 |
| Job name prefix | `sub_ase.` |

## Conda Environments

Two environments, same set of packages:
- **`dpgen`** — for DP-GEN joint calculations (2023-04-04 created, Python 3.10.10)
- **`ase_vasp`** — for standalone VASP calculations (2026-06-04 cloned from `dpgen`)

All dependency versions are identical across both environments:

| Package | Version |
|---------|---------|
| Python | 3.10.10 |
| ASE | 3.22.1 |
| numpy | 1.24.2 |
| scipy | 1.10.1 |
| pymatgen | 2023.3.23 |
| pandas | 2.0.0 |
| matplotlib | 3.7.1 |
| ase_vasp | 1.0.0 |

### Environment Creation (Important)

**Cluster network constraints**:
- OS: CentOS 7, GLIBC 2.17
- Only conda `defaults` channel (repo.anaconda.com) is reachable via HTTP proxy
- conda-forge is **blocked** by proxy — do NOT use
- PyPI bandwidth is ~11 kB/s (too slow for large packages)
- Domestic mirrors (TUNA/Aliyun/USTC) unreachable (DNS blocked)

**Creating a new env**: Due to network constraints and GLIBC 2.17 requirement, `conda create --clone <existing_env>` is the only viable approach. New conda environments may fetch packages that require GLIBC 2.25+ and fail.

### Activation in Submission Scripts

```bash
source /public1/soft/modules/module.sh
source /public1/soft/other/module.sh
source activate ase_vasp
module load vasp/5.4.4-intel17-aocl-opt-sol-nbo-vtst
export VASP_PP_PATH="/public1/home/scb0540/bin"
```

## Key File Paths

| File | Path |
|------|------|
| Submission script (std) | `/public1/home/scb0540/script/ase/sub_ase_std.sh` |
| Submission script (gam) | `/public1/home/scb0540/script/ase/sub_ase_gam.sh` |
| Python runner template | `/public1/home/scb0540/script/ase/ase_gopt.py` |
| ase_vasp package | Installed in dpgen conda env. Import as `from ase_vasp import VaspCalc` |
| VASP binary (std) | `vasp_std` (loaded via module) |
| VASP binary (gam) | `vasp_gam` (loaded via module) |
| Pseudopotentials | `/public1/home/scb0540/bin/` |

## SLURM Quick Reference

```bash
squeue -u scb0540          # Check all jobs
squeue -j <JOBID>          # Check specific job
sbatch <script>            # Submit job
scancel <JOBID>            # Cancel job
sacct -j <JOBID>           # Job accounting info
```

## File Cleanup Policy

- **Default**: Do NOT delete any files after job completion. All output files are preserved.
- **On request only**: Only clean up when user explicitly asks, following their exact instructions.
- **Template behavior**: The `ase_gopt.py` template's cleanup block is commented out by default.
