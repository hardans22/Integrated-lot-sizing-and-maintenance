#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=70G
#SBATCH --time=100:00:00
####SBATCH --output=/dev/null
#SBATCH --partition=optimumlong
##SBATCH --nodelist=optimum[06]


module load julia
module load gurobi
/usr/bin/time -v julia  /home/danhar/Documents/julia/Resolve_MILP_MTN_1/resolve_milp.jl

