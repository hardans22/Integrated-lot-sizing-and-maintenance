#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=10G
#SBATCH --time=6:00:00
####SBATCH --output=/dev/null
#SBATCH --partition=optimum
##SBATCH --nodelist=optimum[02]


module load julia
module load gurobi
/usr/bin/time -v julia  /home/danhar/Documents/julia_after_IWLS/Resolve_MILP_MTN_2/resolve_milp.jl

