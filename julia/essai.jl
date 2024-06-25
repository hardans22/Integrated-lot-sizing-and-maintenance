using Gurobi
using Libdl

# Si Gurobi est installé dans un chemin non standard, spécifiez le chemin ici
const ENV["GUROBI_HOME"] = "/opt/gurobi1001/linux64"
const ENV["GRB_LICENSE_FILE"] = "/opt/gurobi1001/linux64/gurobi.lic"

# Construire le chemin des bibliothèques
const GUROBI_LIB_PATH = joinpath(ENV["GUROBI_HOME"], "lib")

# Ajouter le chemin de la bibliothèque Gurobi à l'environnement Julia
push!(Libdl.DL_LOAD_PATH, GUROBI_LIB_PATH)
