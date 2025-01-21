using PyCall, Statistics, DataFrames, XLSX


pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")

include("../RFFO_plant_Zkt.jl")
include("buildM_plant.jl")
include("../get_milp_obj_values.jl")

option_instance = ""
alpha = 0.7
ChangeOutputFiles = true
cost_config = "config2"
model_type = "PLANT_Zkt"

cost_config = ARGS[1]
gamma = parse(Float64, ARGS[2])
delta = parse(Float64, ARGS[3])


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

Outputs_fold = first_fold*second_fold*third_fold

if ChangeOutputFiles
    if option_instance == "ABC"
        if model_type == "INITIAL_Zkt"
            path_file = "."*Outputs_fold*"result_RFFO_Zkt_ABC.txt"
        elseif model_type == "PLANT_Zkt"
            path_file = "."*Outputs_fold*"result_RFFO_plant_Zkt_ABC.txt"
        end 
    else
        if model_type == "INITIAL_Zkt"
            path_file = "."*Outputs_fold*"result_RFFO_Zkt.txt"
        elseif model_type == "PLANT_Zkt"
            path_file = "."*Outputs_fold*"result_RFFO_plant_Zkt.txt"
        end
    end 
    file = open(path_file, "w")

    if model_type == "INITIAL_Zkt"
        write(file, "\nRFFO AVEC MODEL INITIAL ZKT ")
    elseif model_type == "PLANT_Zkt"
        write(file, "\nRFFO AVEC MODEL FACILITY LOCATION ZKT ")
    end
    write(file, "\nGAMMA = "*string(gamma))
    write(file, "\nDELTA = "*string(delta))
end 

println("GAMMA = ", gamma)
println("DELTA = ", delta)

#println("\nEssai pour compilation")
p = 20
t = 5
for version in 1:2
    if option_instance == "ABC"
        file_p = "../instances/instances_config_1_ABC/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
    else
        file_p = "../instances/instances_config_1/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
    end    
    instance = init.gen_instance(p,t, fp=file_p)
    instance["P"] = 1:p
    instance["T"] = 1:t
    instance["t"] = t
    instance["p"] = p 

    wSize = 3
    step = 1

    model = buildM_Zkt(instance,"RF", 18, gamma, delta)

    rslt = RelaxAndFix_column(model, wSize, step, instance, 60)
    
    ssy = rslt["sy"]
    ssz = rslt["sz"]
    mdl = buildM_Zkt(instance,"FO", 18, gamma, delta)

    rslt_rf = FixAndOptimize_column(mdl, ssy, ssz, wSize, step, instance, 60)
end    

#Les informations necessaires 

if model_type == "INITIAL_Zkt"
    f_path = "./MILP_RESULTS"*Outputs_fold*"all_instances_result_milp_Zkt_1_thread.xlsx"
elseif model_type == "PLANT_Zkt"
    f_path = "./MILP_RESULTS"*Outputs_fold*"all_instances_result_plant_Zkt_1_thread.xlsx"
end
all_milp_obj = get_milp_obj_values(f_path)


rf_all_size = Dict("5" => 2, "10" =>3, "25" => 6)
        
rf_all_step = Dict("5" => 1, "10" =>1, "25" => 3)

fo_all_size = Dict("5" => 3, "10" =>5, "25" => 10)
        
fo_all_step = Dict("5" => 1, "10" =>1, "25" => 3)

list_p = [20] 
list_t = [25]
group_instances = []
means_rf_obj = []
means_rf_gap = []
means_rf_time = []
means_fo_obj = []
means_fo_gap = []
means_fo_time = []
means_time_total = []
nbr_opt = []

list_instances = []
list_rf_obj = []
list_rf_gap = []
list_rf_time = []
list_fo_obj = []
list_fo_gap = []
list_fo_time = []
list_time_total = []
list_opt_or_not = []


for p in list_p
    for t in list_t
        println("\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")

        version = 1
        println("p = ", p)
        println("t = ", t)
    
        instance = string(p)*"_"*string(t)
        milp_obj = all_milp_obj[instance]
        push!(group_instances, instance)

        allgap = Dict()
        alltimes = Dict()
        nbr_instance = 10
        
        rfSize = rf_all_size[string(t)]
        rfStep = rf_all_step[string(t)]
        foSize = fo_all_size[string(t)]
        foStep = fo_all_step[string(t)]

        rfObjectifs = []
        foObjectifs = []
        rf_times = []
        fo_times = []
        rf_gap_value = []
        fo_gap_value = []
        list_opt_or_not_instance = []
        if ChangeOutputFiles
            write(file, "\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")
            if option_instance == "ABC"
            write(file, "\nInstance ABC")
            end
            write(file, "\np = "*string(p))
            write(file, "\nt = "*string(t))
            write(file, "\nrfSize = "*string(rfSize))
            write(file, "\nrfStep = "*string(rfStep))
            write(file, "\nfoSize = "*string(foSize))
            write(file, "\nfoStep = "*string(foStep))
        end

        println("rfSize = ", rfSize)
        println("rfStep = ", rfStep)
        println("foSize = ", foSize)
        println("foStep = ", foStep)
        for version in 1:nbr_instance
            
            #=println("\n\n--------------------INSTANCE ", version, "------------------------\n")
            write(file, "\n\n--------------------INSTANCE "*string(version)*"------------------------")
            =#
            push!(list_instances, instance*"_"*string(version))
            if option_instance == "ABC"
                file_path = "../instances/instances_config_1_ABC/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
            else
                file_path = "../instances/instances_config_1/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
            end    
            instance_dict = init.gen_instance(p,t, fp=file_path); 
            instance_dict["P"] = 1:p;
            instance_dict["T"] = 1:t;
            instance_dict["t"] = t
            instance_dict["p"] = p 
            instance_dict["alpha"] = alpha
            if cost_config == "config2"
                temp = instance_dict["mtn_cost"]
                instance_dict["mtn_cost"] = [temp[l]*p for l in 1:t]
            end
            if cost_config == "config3"
                temp = instance_dict["mtn_cost"]
                instance_dict["mtn_cost"] = [temp[l]*(p/2) for l in 1:t]
            end
            #alpha = instance_dict["alpha"]
            C_max = instance_dict["C_max"]
            mtn_cost = instance_dict["mtn_cost"]
            set_up_cost = instance_dict["set_up_cost"]
            #=
            println("RELAX AND FIX ")
            write(file, "\nRELAX AND FIX")
            =#
            milp_limit = 360.0
            rfmodel = buildM_Zkt(instance_dict,"RF", milp_limit, gamma, delta)
            time_limit = 3600

            begin_time = time()
            result_rf = RelaxAndFix_column(rfmodel, rfSize, rfStep, instance_dict, time_limit)
            rf_timeElapsed = round(time() - begin_time, digits = 4)

            sx = result_rf["sx"]
            sy = result_rf["sy"]
            sz = result_rf["sz"]
            sc = result_rf["sc"]
            iterations = result_rf["iterations"]
            #println("\t\t Iterations  = ", iterations)
            if model_type == "INITIAL_Zkt"
                sI = result_rf["sI"]
            end
            rf_obj = round(result_rf["obj"], digits = 2)
            #=
            println("Objectif = ", rf_obj)
            write(file, "\nObjectif = "*string(rf_obj))
            =#
            push!(rfObjectifs, rf_obj)
            push!(rf_times, rf_timeElapsed)
            #=
            println("FIX AND OPTIMIZE ")
            write(file, "\nFIX AND OPTIMIZE")
            =#
            fomodel = buildM_Zkt(instance_dict,"FO", milp_limit, gamma, delta)
            if rf_timeElapsed < 3600
                time_limit = 7200 - rf_timeElapsed
            end 
            begin_time = time()
            fo_timeElapsed = 0
            counter = 1
            fo_obj = 0
            fo_gap = 0
            while fo_timeElapsed < time_limit && counter <=1
                result_fo = FixAndOptimize_column(fomodel, sy, sz, foSize, foStep, instance_dict, time_limit)
                fo_timeElapsed += round(time() - begin_time, digits = 4)
                sx = result_fo["sx"]
                sy = result_fo["sy"]
                sz = result_fo["sz"]
                sc = result_fo["sc"]
                iterations = result_fo["iterations"]
                println("\t\t Iterations  = ", iterations)

                if model_type == "INITIAL_Zkt"
                    sI = result_rf["sI"]
                end
                fo_obj = round(result_fo["obj"], digits  = 2)
                #=
                println("Objectif = ", fo_obj)
                write(file, "\nObjectif = "*string(fo_obj))
                println("Feasibility of solution : ", verify_solution(sx, sI, sy, sz, sc, instance_dict))
                write(file, "\nFeasibility of solution : "*string(verify_solution(sx, sI, sy, sz, sc, instance_dict)))
                =#
                fo_gap = round((fo_obj-milp_obj[version])/milp_obj[version]*100, digits = 2)
                counter += 1
            end
            rf_gap = round((rf_obj-milp_obj[version])/milp_obj[version]*100, digits = 2)
            push!(foObjectifs, fo_obj)
            push!(fo_times, fo_timeElapsed)     
            rf_gap = round((rf_obj-milp_obj[version])/milp_obj[version]*100, digits = 2)
            fo_gap = round((fo_obj-milp_obj[version])/milp_obj[version]*100, digits = 2)
            push!(rf_gap_value, rf_gap)
            push!(fo_gap_value, fo_gap)

            if fo_gap <= 0.00
                push!(list_opt_or_not, 1)
                push!(list_opt_or_not_instance, 1)

            else
                push!(list_opt_or_not, 0)
                push!(list_opt_or_not_instance, 0)
            end
            
        end 
        
        append!(list_rf_obj, rfObjectifs)
        append!(list_rf_gap, rf_gap_value)
        append!(list_rf_time, rf_times)
        append!(list_fo_obj, foObjectifs)
        append!(list_fo_gap, fo_gap_value)
        append!(list_fo_time, fo_times)
        append!(list_time_total, rf_times .+ fo_times)
    

        rf_obj_mean = round(mean(rfObjectifs), digits = 2)
        rfg_mean = round(mean(rf_gap_value),digits = 2)
        rft_mean = round(mean(rf_times), digits = 4)
        fo_obj_mean = round(mean(foObjectifs), digits = 2)
        fog_mean = round(mean(fo_gap_value),digits = 2)
        fot_mean = round(mean(fo_times), digits = 4)
        time_total = rft_mean + fot_mean
        

        push!(means_rf_obj, rf_obj_mean)
        push!(means_rf_gap, rfg_mean)
        push!(means_rf_time, rft_mean)
        push!(means_fo_obj, fo_obj_mean)
        push!(means_fo_gap, fog_mean)
        push!(means_fo_time, fot_mean) 
        push!(means_time_total, time_total)
        push!(nbr_opt, sum(list_opt_or_not_instance))
        
        if ChangeOutputFiles
            write(file, "\n\n--------------------RESULTATS--------------------")
            write(file, "\nMoyenne des objectifs pour le relax-and-fix = "*string(rf_obj_mean))
            write(file, "\nMoyenne des gaps pour le relax-and-fix = "*string(rfg_mean))
            write(file, "\nMoyenne des temps pour le relax-and-fix = "*string(rft_mean))
            write(file, "\nLes objectifs avec RF :  "*string(rfObjectifs))
            write(file, "\n\n\nMoyenne des objectifs pour le fix-and-optimize = "*string(fo_obj_mean))
            write(file, "\nMoyenne des temps pour le fix-and-optimize = "*string(fot_mean))
            write(file, "\nMoyenne des gaps pour le fix-and-optimize = "*string(fog_mean))
            write(file, "\nLes objectifs avec FO :  "*string(foObjectifs))
            write(file, "\nTemps total = "*string(time_total))
        end

        println("\nMoyenne des objectifs pour le relax-and-fix = ", rf_obj_mean)
        println("Moyenne des gaps pour le relax-and-fix = ", rfg_mean)
        println("Moyenne des temps pour le relax-and-fix = ", rft_mean)
        println("\nLes objectifs avec RF : ", rfObjectifs)
        println("\nMoyenne des objectifs pour le fix-and-optimize = ", fo_obj_mean)
        println("Moyenne des gaps pour le fix-and-optimize = ", fog_mean)
        println("Moyenne des temps pour le fix-and-optimize = ", fot_mean)
        println("\nLes objectifs avec FO : ", foObjectifs)
        println("\nTemps total = ",time_total)
    end
end

if ChangeOutputFiles
    dataframe1 = DataFrames.DataFrame(Instances = group_instances, rfObjectif = means_rf_obj,  rfGap= means_rf_gap, rfTime = means_rf_time, foObjectif = means_fo_obj,  foGap= means_fo_gap, foTime = means_fo_time, RFFOTime = means_time_total, NbrOpt = nbr_opt)
    dataframe2 = DataFrames.DataFrame(Instances = list_instances, rfObjectif = list_rf_obj,  rfGap= list_rf_gap, rfTime = list_rf_time, foObjectif = list_fo_obj,  foGap= list_fo_gap, foTime = list_fo_time, RFFOTime = list_time_total, OptOrNot = list_opt_or_not)
    
    if model_type == "INITIAL_Zkt"
        if option_instance == "ABC"
            XLSX.writetable("."*Outputs_fold*"result_RFFO_Zkt_ABC.xlsx", dataframe1, overwrite=true)
            XLSX.writetable("."*Outputs_fold*"all_instances_result_RFFO_Zkt_ABC.xlsx", dataframe2, overwrite=true)
        else
            XLSX.writetable("."*Outputs_fold*"result_RFFO_Zkt.xlsx", dataframe1, overwrite=true)
            XLSX.writetable("."*Outputs_fold*"all_instances_result_RFFO_Zkt.xlsx", dataframe2, overwrite=true)
        end
    
    elseif model_type == "PLANT_Zkt"
        if option_instance == "ABC"
            XLSX.writetable("."*Outputs_fold*"result_RFFO_plant_Zkt_ABC.xlsx", dataframe1, overwrite=true)
            XLSX.writetable("."*Outputs_fold*"all_instances_result_RFFO_plant_Zkt_ABC.xlsx", dataframe2, overwrite=true)
        else
            XLSX.writetable("."*Outputs_fold*"result_RFFO_plant_Zkt.xlsx", dataframe1, overwrite=true)
            XLSX.writetable("."*Outputs_fold*"all_instances_result_RFFO_plant_Zkt.xlsx", dataframe2, overwrite=true)
        end
    end        
end     
