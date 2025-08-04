#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=48:00:00
#SBATCH --array=1-54
#SBATCH --output=arrayjob_%A_%a.out
#SBATCH --partition=optimum

# chacune des tâches doit être capable de déterminer qui elle
# est en fonction de son indice dans le array slurm.
# pour cela, on fait toutes les combinaisons possibles
# et si l'indice concorde alors c'est nous et on
# exécute le programme avec les bons arguments.

i=1
for model_type in PLANT_Zt PLANT_Zkt
do
    for config in config1 config2 config3
    do
        for gamma in 2 3 5
        do
            for delta in 0.1 0.3 0.5
            do
                if [ $SLURM_ARRAY_TASK_ID -eq $i ]
                then
                    module load julia
                    module load gurobi
                    /usr/bin/time -v julia /home/danhar/Documents/julia_after_IWLS/RELAX_AND_FIX_AND_FIX_AND_OPTIMIZE/RFFO_dirac_degrad_with_Y/main_RFFO.jl $model_type $config $gamma $delta
                fi
                (( i = $i +1 ))
            done
        done
    done
done
