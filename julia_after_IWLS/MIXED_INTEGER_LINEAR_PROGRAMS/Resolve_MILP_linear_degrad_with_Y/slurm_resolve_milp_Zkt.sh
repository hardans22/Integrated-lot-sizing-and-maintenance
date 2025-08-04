#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=15G
#SBATCH --time=48:00:00
#SBATCH --array=1-36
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
    for beta in 0.05 0.10 0.15
    do
        for nbr_p in 5 20 50 100
        do
        if [ $SLURM_ARRAY_TASK_ID -eq $i ]
        then
            module load julia
            module load gurobi
            /usr/bin/time -v julia /home/danhar/Documents/julia_after_IWLS/MIXED_INTEGER_LINEAR_PROGRAMS/Resolve_MILP_linear_degrad_with_Y/resolve_milp_Zkt.jl $config $beta $nbr_p
        fi
        (( i = $i +1 ))
        done
    done
done
