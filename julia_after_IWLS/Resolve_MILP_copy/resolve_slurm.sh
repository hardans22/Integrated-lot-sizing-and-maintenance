#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=70G
#SBATCH --time=48:00:00
####SBATCH --output=/dev/null
#SBATCH --partition=optimum
##SBATCH --nodelist=optimum[06]


module load julia
module load gurobi
/usr/bin/time -v julia  /home/danhar/Documents/julia/Resolve_MILP_copy/resolve_milp.jl

