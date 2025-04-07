include("model_plant.jl")
include("../get_rf_rffo_infos.jl")
include("../run_file_Zt.jl")
include("../run_file_Zkt.jl")

option_instance = ""
nbr_thread = 1
silent = true
ChangeOutputFiles = true

model_type = "PLANT_Zt"

compare_type = ARGS[1]
model_type = ARGS[2]
cost_config = ARGS[3]
gamma = parse(Int64, ARGS[4])
delta = parse(Float64, ARGS[5])
#nbr_p = parse(Int, ARGS[4])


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

#=
if nbr_p == 5
    third_fold = "Items_5/"
elseif nbr_p == 20
    third_fold = "Items_20/"
elseif nbr_p == 50
    third_fold = "Items_50/"
elseif nbr_p == 100
    third_fold = "Items_100/"
end
=#

if delta == 0.1
    third_fold = "Outputs_delta_0.1/"
elseif delta == 0.3
    third_fold = "Outputs_delta_0.3/"
elseif delta == 0.5
    third_fold = "Outputs_delta_0.5/"
end

if compare_type == "RF"
    fourth_fold = "RF_comparison/"
elseif compare_type == "RFFO"
    fourth_fold = "RFFO_comparison/"
end

Outputs_fold = "./"*first_fold*second_fold*third_fold*fourth_fold
println(Outputs_fold)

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
    
    if option_instance == "ABC"
        write(Outputs_file, "\n INSTANCE ABC")
    else
        write(Outputs_file, "\n INSTANCE CLASSIQUE")
    end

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

if model_type == "PLANT_Zt"
    RFFO_results_fp = "./RFFO_results/"*first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
elseif model_type == "PLANT_Zkt"
    RFFO_results_fp = "./RFFO_results/"*first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
end 

if compare_type == "RF"
    Time_dict = get_rf_rffo_time(RFFO_results_fp, "RF")
    H_obj_dict = get_rf_rffo_obj(RFFO_results_fp, "RF")
elseif compare_type == "RFFO"
    Time_dict = get_rf_rffo_time(RFFO_results_fp, "RFFO")
    H_obj_dict = get_rf_rffo_obj(RFFO_results_fp, "RFFO")
end
#println(RF_time_dict)


degrad_coef = Dict("gamma" => gamma, "delta" => delta, "alpha" => 0, "beta" => 0)

if model_type == "PLANT_Zt"
    running_Zt(model_mip_zt, cost_config, degrad_coef, Outputs_fold, Outputs_file, Time_dict, H_obj_dict)
elseif model_type == "PLANT_Zkt"
    running_Zkt(model_mip_zkt, cost_config, degrad_coef, Outputs_fold, Outputs_file, Time_dict, H_obj_dict)
    
end