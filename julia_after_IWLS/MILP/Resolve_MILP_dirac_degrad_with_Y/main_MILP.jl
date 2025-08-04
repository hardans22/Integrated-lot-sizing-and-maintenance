using PyCall, Statistics, DataFrames, XLSX

include("model_plant.jl")
include("../get_rf_rffo_infos.jl")
include("../run_file.jl")

option_instance = ""
nbr_thread = 1
silent = true
ChangeOutputFiles = true

model_type = "PLANT_Zt"

model_type = ARGS[1]
cost_config = ARGS[2]
gamma = parse(Int64, ARGS[3])
delta = parse(Float64, ARGS[4])
nbr_p = parse(Int64, ARGS[5])


if cost_config == "config1"
    first_fold = "MTN-COST-CONFIG-1/"
elseif cost_config == "config2"
    first_fold = "MTN-COST-CONFIG-2/"
elseif cost_config == "config3"
    first_fold = "MTN-COST-CONFIG-3/"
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

if nbr_p == 5
    fourth_fold = "Items_5/"
elseif nbr_p == 20
    fourth_fold = "Items_20/"
elseif nbr_p == 50
    fourth_fold = "Items_50/"
elseif nbr_p == 100
    fourth_fold = "Items_100/"
end


Outputs_fold = "./"*first_fold*second_fold*third_fold*fourth_fold


if ChangeOutputFiles
    if model_type == "PLANT_Zt"
        path_file = Outputs_fold*"result_plant_Zt_"*string(nbr_thread)*"_thread.txt"
    elseif model_type == "PLANT_Zkt"
        path_file = Outputs_fold*"result_plant_Zkt_"*string(nbr_thread)*"_thread.txt"
    end
    Outputs_file = open(path_file, "w") 

    if model_type == "PLANT_Zt"
        println("MODEL PLANT Z_T WITH ", nbr_thread, " THREADS")
        write(Outputs_file, "MODEL PLANT Z_T WITH "*string(nbr_thread)*" THREADS")
    elseif model_type == "PLANT_Zkt"
        println("MODEL PLANT Z_KT WITH ", nbr_thread, " THREADS")
        write(Outputs_file, "MODEL PLANT Z_KT WITH "*string(nbr_thread)*" THREADS")
    end

    write(Outputs_file, "\nGAMMA = "*string(gamma))
    write(Outputs_file, "\nDELTA = "*string(delta))
    
    write(Outputs_file, "\n INSTANCE CLASSIQUE")
    

    if cost_config == "config2"
        write(Outputs_file, "\n MAINTENANCE COST CONFIG 2 ")
    elseif cost_config == "config3"
        write(Outputs_file, "\n MAINTENANCE COST CONFIG 3 ")
    else
        write(Outputs_file, "\nMAINTENANCE COST CONFIG 1: (Coût de maintenance et de setup dans le même intervalle) ")
    end
end

println("GAMMA = ", gamma)
println("DELTA = ", delta)

if option_instance == "ABC"
    println("\nINSTANCE ABC")
else
    println("\nINSTANCE CLASSIQUE")
end

if cost_config == "config2"
    println("\nMAINTENANCE COST CONFIG 2 ")
elseif cost_config == "config3"
    println("\nMAINTENANCE COST CONFIG 3 ")
else
    println("\n MAINTENANCE COST CONFIG 1: (Coût de maintenance et de setup dans le même intervalle) ")
end


degrad_coef = Dict("gamma" => gamma, "delta" => delta, "alpha" => 0, "beta" => 0)

running(model_type, cost_config, degrad_coef, nbr_p, Outputs_fold, Outputs_file)
