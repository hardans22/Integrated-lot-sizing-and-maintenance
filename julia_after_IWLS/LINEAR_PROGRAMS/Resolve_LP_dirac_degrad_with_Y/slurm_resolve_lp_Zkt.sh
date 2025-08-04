#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=1G
#SBATCH --time=00:15:00
#SBATCH --array=1-27
#SBATCH --output=arrayjob_%A_%a.out
#SBATCH --partition=testing

# chacune des tâches doit être capable de déterminer qui elle
# est en fonction de son indice dans le array slurm.
# pour cela, on fait toutes les combinaisons possibles
# et si l'indice concorde alors c'est nous et on
# exécute le programme avec les bons arguments.

i=1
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
                /usr/bin/time -v julia /home/danhar/Documents/julia_after_IWLS/LINEAR_PROGRAMS/Resolve_LP_dirac_degrad/resolve_lp_Zkt.jl $config $gamma $delta $nbr_p
            fi
            (( i = $i +1 ))
        done
    done
done
