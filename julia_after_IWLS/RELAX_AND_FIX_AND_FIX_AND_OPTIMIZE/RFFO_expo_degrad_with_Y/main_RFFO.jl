using PyCall, Statistics, DataFrames, XLSX, JSON


pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")

include("buildM_plant.jl")

option_instance = ""
ChangeOutputFiles = true

model_type = ARGS[1]
cost_config = ARGS[2]
alpha = parse(Float64, ARGS[3])

if model_type == "PLANT_Zt"
    include("../run_file_Zt.jl")
elseif model_type == "PLANT_Zkt"
    include("../run_file_Zkt.jl")
end

if cost_config == "config1"
    first_fold = "/MTN-COST-CONFIG-1"
elseif cost_config == "config2"
    first_fold = "/MTN-COST-CONFIG-2"
elseif cost_config == "config3"
    first_fold = "/MTN-COST-CONFIG-3"
end 

if alpha == 0.7
    second_fold = "/Outputs_alpha_0.7/"
elseif alpha == 0.8
    second_fold = "/Outputs_alpha_0.8/"
elseif alpha == 0.9
    second_fold = "/Outputs_alpha_0.9/"
end 

Outputs_folds = first_fold*second_fold

if ChangeOutputFiles
    if model_type == "PLANT_Zt"
        if option_instance == "ABC"
            path_file = "."*Outputs_folds*"result_RFFO_plant_Zt_ABC.txt"
        else
            path_file = "."*Outputs_folds*"result_RFFO_plant_Zt.txt"
        end
    elseif model_type == "PLANT_Zkt"
        if option_instance == "ABC"
            path_file = "."*Outputs_folds*"result_RFFO_plant_Zkt_ABC.txt"
        else
            path_file = "."*Outputs_folds*"result_RFFO_plant_Zkt.txt"
        end
    end 
    
    Output_file = open(path_file, "w")

    if model_type == "PLANT_Zt"
        println("RFFO AVEC MODEL FACILITY LOCATION ZT ")
        write(Output_file, "\nRFFO AVEC MODEL FACILITY LOCATION ZT ")
    elseif model_type == "PLANT_Zkt"
        println("RFFO AVEC MODEL FACILITY LOCATION ZKT ")
        write(Output_file, "\nRFFO AVEC MODEL FACILITY LOCATION ZKT ")
    end
    write(Output_file, "\nalpha = "*string(alpha))
end 

println("ALPHA = ", alpha)

degrad_coef = Dict("gamma" => 0, "delta" => 0, "alpha" => alpha, "beta" => 0)

if model_type == "PLANT_Zt"
    running_Zt(buildM_Zt, Output_file, Outputs_folds, cost_config, degrad_coef)
elseif model_type == "PLANT_Zkt"
    running_Zkt(buildM_Zkt, Output_file, Outputs_folds, cost_config, degrad_coef)
end