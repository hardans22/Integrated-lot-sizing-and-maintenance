#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=10G
#SBATCH --time=48:00:00
#SBATCH --array=1-108
#SBATCH --output=arrayjob_%A_%a.out
#SBATCH --partition=optimum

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
            for nbr_p in 5 20 50 100
            do
            if [ $SLURM_ARRAY_TASK_ID -eq $i ]
            then
                module load julia
                module load gurobi
                /usr/bin/time -v julia /home/danhar/Documents/julia_after_IWLS/MIXED_INTEGER_LINEAR_PROGRAMS/Resolve_MILP_dirac_degrad_with_Y/resolve_milp_Zkt.jl $config $gamma $delta $nbr_p
            fi
            (( i = $i +1 ))
            done
        done
    done
done
