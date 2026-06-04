# VaspCalc API Reference

## VaspCalc Class

```python
from ase_vasp import VaspCalc, fix_atoms

calc = VaspCalc(job_type, work_dir, parameters_dict).calc
atoms.calc = calc
energy = atoms.get_potential_energy()
```

### Constructor Parameters

| Param | Type | Description |
|-------|------|-------------|
| `job_type` | str | One of 8 supported types (see below) |
| `work_dir` | str | Output directory for VASP files |
| `parameters_dict` | dict | Key-value overrides for VASP INCAR parameters |

### Default INCAR Values

```python
ncore=16, istart=1, icharg=1, lwave=False, lcharg=False,
xc='PBE', setups='recommended', algo='F', encut=400,
ismear=0, sigma=0.05, ediff=1E-06, nelmin=5, nelm=300,
lreal='Auto', isym=0, kspacing=0.25, ivdw=11,
ediffg=-0.02, ibrion=2, potim=0.5, nsw=1, isif=2,
ispin=1, addgrid=True
```

### Job Types and Auto-Overrides

| job_type | Auto Overrides | Typical Use |
|----------|---------------|-------------|
| `single_point` | None | Static energy calculation |
| `geometry_opt` | nsw=300 (if unset) | Structure relaxation |
| `cell_opt` | isif=3, nsw=60 | Full cell + ion relaxation |
| `cell_opt_7` | isif=7, nsw=20 | Volume-only relaxation |
| `dos` | ediff=1e-7, lorbit=11, nedos=1000 | Density of states |
| `bader` | ediff=1e-7, lwave=True, lcharg=True, laechg=True | Bader charge analysis |
| `freq` | ediff=1e-7, ibrion=5, potim=0.015, nfree=2 | Frequency calculation |
| `md` | del ibrion/ediffg/isif, nsw=500, smass=0, mdalgo=2 | Molecular dynamics |

### Common Parameter Override Examples

```python
# Geometry optimization of slab with high cutoff
{"encut": 600, "lasph": True, "nsw": 200}

# DOS calculation with spin polarization
{"ispin": 2, "encut": 600}

# MD with specific temperature
{"tebeg": 400, "teend": 400, "nsw": 5000, "potim": 1.5}

# Cell optimization
{"encut": 700, "nsw": 80}

# Single point with custom K-points
{"kspacing": None, "kpts": [4, 4, 1]}
```

## fix_atoms Function

```python
def fix_atoms(atoms, interval, direct='z', is_abs_coord=False):
```

| Param | Type | Description |
|-------|------|-------------|
| `atoms` | ase.Atoms | Structure to constrain |
| `interval` | list[float, float] | [min, max] coordinate range to fix |
| `direct` | str | Coordinate axis: 'x', 'y', or 'z'. Default 'z'. |
| `is_abs_coord` | bool | True = absolute (Angstrom), False = fractional. Default False. |

Example for slab (fix bottom half in z):
```python
atoms = fix_atoms(atoms, [0, 0.50])
```

## ase_gopt.py Template Workflow

1. Auto-discover `.vasp` structure files in current directory
2. Read structure with `read()` from ASE
3. Fix atoms in z-range [0, 0.50] (fractional) — user-configurable
4. Create `VaspCalc(work_dir='.', job_type='geometry_opt', parameters_dict={...})`
5. Run calculation
6. Cleanup (commented out by default): optional deletion of intermediate VASP output files
7. Rename `vasprun.xml` -> `vasprun_<structure_name>.xml`
8. Write `done` marker file
