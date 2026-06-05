from ase.io import read, write
from ase import Atoms
from ase.calculators.vasp import Vasp
import sys
import pandas as pd
import numpy as np
from ase_vasp import VaspCalc, fix_atoms
import os

def find_file(file_list):
    for file in file_list:
        if '.vasp' in file:
            file_name = file
            break
    return file_name

file_list = os.listdir('.')
file_name = find_file(file_list)

atoms = read(file_name, format='vasp')

# Skip fix_atoms if structure already has Selective Dynamics constraints
has_constraints = any(atom.tag != 0 for atom in atoms)
if not has_constraints:
    atoms = fix_atoms(atoms, [0, 0.50])

calc = VaspCalc('geometry_opt', '.',
                {'setups': {'base': 'recommended'}, 'kspacing': 0.25, 'lreal': 'Auto', 'ismear': 0,
                 'sigma': 0.05, 'encut': 600, 'lasph': True, 'nsw': 200}).calc
atoms.calc = calc
atoms.get_total_energy()

# === Cleanup section (disabled by default) ===
# Only enable if user explicitly asks to delete unnecessary files.
# When enabled, delete only the files the user specifies.
# del_file = ["DOSCAR", "EIGENVAL", "IBZKPT", "POTCAR", "XDATCAR", "OUTCAR", "PCDAT"]
# for f in del_file:
#     if os.path.exists(f):
#         os.remove(f)
# === End cleanup ===
vasprun_file_name = file_name.split(".")[0]+"_vasprun.xml"
os.rename("vasprun.xml", vasprun_file_name)

with open("done", 'w') as file:
    pass
