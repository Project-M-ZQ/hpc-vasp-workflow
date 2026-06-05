#!/bin/bash
#SBATCH -J ase_calc            # <-- 提交前修改此名称以区分任务（如 RuSnZnH_gopt）
#SBATCH -p amd_256
#SBATCH -N 1
#SBATCH -n 64
source /public1/soft/modules/module.sh
source /public1/soft/other/module.sh
source /public1/home/scb0540/software-scb0540/mambaforge/etc/profile.d/conda.sh
conda activate ase_vasp_env
module load vasp/5.4.4-intel17-aocl-opt-sol-nbo-vtst
export VASP_COMMAND="mpirun -np 64 vasp_std"
export VASP_PP_PATH="/public1/home/scb0540/bin"
