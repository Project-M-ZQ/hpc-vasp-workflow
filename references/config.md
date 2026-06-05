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

### Default VASP Environment: `ase_vasp_env`

Used for standalone VASP calculations. Installed via mambaforge conda, activated through `conda.sh`:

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

### Environment Creation Notes

- **OS**: CentOS 7, GLIBC 2.17 — requires Python from conda-forge (defaults channel Python ≥3.10.20 needs GLIBC 2.28)
- **conda-forge**: reachable; use for all package installs to get GLIBC 2.17-compatible builds
- **PyPI**: may timeout for large downloads (~11 kB/s)
- **ase_vasp install**: `pip install <source_dir> --no-build-isolation` to avoid build isolation hangs on HPC

### Activation in Submission Scripts

```bash
source /public1/soft/modules/module.sh
source /public1/soft/other/module.sh
source /public1/home/scb0540/software-scb0540/mambaforge/etc/profile.d/conda.sh
conda activate ase_vasp_env
module load vasp/5.4.4-intel17-aocl-opt-sol-nbo-vtst
export VASP_COMMAND="mpirun -np 64 vasp_std"
export VASP_PP_PATH="/public1/home/scb0540/bin"
```

## Key File Paths

| File | Path |
|------|------|
| Submission script (std) | `/public1/home/scb0540/script/ase/sub_ase_std.sh` |
| Submission script (gam) | `/public1/home/scb0540/script/ase/sub_ase_gam.sh` |
| Python runner template | `/public1/home/scb0540/script/ase/ase_gopt.py` |
| ase_vasp package | Installed in ase_vasp_env conda env. Import as `from ase_vasp import VaspCalc` |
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
