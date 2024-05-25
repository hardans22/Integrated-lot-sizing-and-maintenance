#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=15G
#SBATCH --time=4:00:00
####SBATCH --output=/dev/null
#SBATCH --partition=optimum

module load julia
module load gurobi
/usr/bin/time -v julia  /home/danhar/Documents/julia/RFFO/main_RFFO.jl

