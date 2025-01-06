#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=1G
#SBATCH --time=00:10:00
####SBATCH --output=/dev/null
#SBATCH --partition=optimumlong
##SBATCH --nodelist=optimum[06]


module load julia
module load gurobi
/usr/bin/time -v julia  /home/danhar/Documents/julia/Resolve_LP/resolve_lp.jl

