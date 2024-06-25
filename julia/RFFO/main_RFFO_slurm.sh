#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=30G
#SBATCH --time=48:00:00
####SBATCH --output=/dev/null
##SBATCH --partition=optimum
#SBATCH --nodelist=optimum[02]


module load julia
module load gurobi
/usr/bin/time -v julia  /home/danhar/Documents/julia/RFFO/main_RFFO.jl

