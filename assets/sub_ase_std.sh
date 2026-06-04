#!/bin/bash
#SBATCH -J ase_calc
#SBATCH -p <YOUR_PARTITION>
#SBATCH -N 1
#SBATCH -n 64
source <YOUR_MODULES_PATH>/module.sh
source <YOUR_MODULES_PATH>/other/module.sh
source activate <YOUR_CONDA_ENV>
module load <YOUR_VASP_MODULE>
export VASP_COMMAND="mpirun -np 64 vasp_std"
export VASP_PP_PATH="<YOUR_VASP_PP_PATH>"
