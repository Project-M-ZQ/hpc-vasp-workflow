#!/bin/bash
#SBATCH -J ase_calc
#SBATCH -p amd_256
#SBATCH -N 1
#SBATCH -n 64
source /public1/soft/modules/module.sh
source /public1/soft/other/module.sh
source activate dpgen
module load vasp/5.4.4-intel17-aocl-opt-sol-nbo-vtst
export VASP_COMMAND="mpirun -np 64 vasp_std"
export VASP_PP_PATH="/public1/home/scb0540/bin"
