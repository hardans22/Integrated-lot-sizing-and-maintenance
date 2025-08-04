using PyCall, Statistics, DataFrames, XLSX

include("buildM_plant.jl")

option_instance = ""
ChangeOutputFiles = true

model_type = ARGS[1]
cost_config = ARGS[2]
gamma = parse(Int64, ARGS[3])
delta = parse(Float64, ARGS[4])

if model_type == "PLANT_Zt"
    include("../run_file_Zt.jl")
elseif model_type == "PLANT_Zkt"
    include("../run_file_Zkt.jl")
end

if cost_config == "config1"
    first_fold = "/MTN-COST-CONFIG-1/"
elseif cost_config == "config2"
    first_fold = "/MTN-COST-CONFIG-2/"
elseif cost_config == "config3"
    first_fold = "/MTN-COST-CONFIG-3/"
end 

if gamma == 2
    second_fold = "Outputs_gamma_2/"
elseif gamma == 3
    second_fold = "Outputs_gamma_3/"
elseif gamma == 5
    second_fold = "Outputs_gamma_5/"
end

if delta == 0.1
    third_fold = "Outputs_delta_0.1/"
elseif delta == 0.3
    third_fold = "Outputs_delta_0.3/"
elseif delta == 0.5
    third_fold = "Outputs_delta_0.5/"
end

Outputs_folds = first_fold*second_fold*third_fold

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
    write(Output_file, "\nGAMMA = "*string(gamma))
    write(Output_file, "\nDELTA = "*string(delta))
end 

println("GAMMA = ", gamma)
println("DELTA = ", delta)

degrad_coef = Dict("gamma" => gamma, "delta" => delta, "alpha" => 0, "beta" => 0)

if model_type == "PLANT_Zt"
    running_Zt(buildM_Zt, Output_file, Outputs_folds, cost_config, degrad_coef)
elseif model_type == "PLANT_Zkt"
    running_Zkt(buildM_Zkt, Output_file, Outputs_folds, cost_config, degrad_coef)
end