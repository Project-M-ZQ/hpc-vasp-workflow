# hpc-vasp-workflow

WorkBuddy skill for BSCC ParaCloud HPC VASP calculation workflow via ASE.

## Overview

Complete pipeline: SSH connect → queue check → workdir creation → file staging → sbatch submission → job monitoring → result collection.

## Files

| Path | Description |
|------|-------------|
| `SKILL.md` | Skill definition and workflow instructions |
| `assets/ase_gopt.py` | Python runner template for VASP calculations |
| `assets/sub_ase_std.sh` | SLURM submission script (vasp_std) |
| `assets/sub_ase_gam.sh` | SLURM submission script (vasp_gam) |
| `references/config.md` | BSCC server and SLURM configuration |
| `references/ase_vasp_api.md` | VaspCalc API reference |

## Supported Job Types

- `single_point` — Static energy calculation
- `geometry_opt` — Structure relaxation
- `cell_opt` / `cell_opt_7` — Cell optimization
- `dos` — Density of states
- `bader` — Bader charge analysis
- `freq` — Frequency calculation
- `md` — Molecular dynamics

## Installation

Copy to `~/.workbuddy/skills/hpc-vasp-workflow/` in your WorkBuddy environment.

## License

MIT
