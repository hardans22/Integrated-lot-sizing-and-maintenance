pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")

include("RFFO_plant_Zt.jl")
include("get_milp_obj_values.jl")

function running_Zt(buildM_Zt, Output_file, Outputs_folds, cost_config, degrad_coef)
    #println("\nEssai pour compilation")
    p = 20
    t = 5
    for version in 1:2
        if option_instance == "ABC"
            instance_f = "../instances/instances_config_1_ABC/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
        else
            instance_f = "../instances/instances_config_1/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
        end    
        instance = init.gen_instance(p,t, fp=instance_f)
        instance["P"] = 1:p
        instance["T"] = 1:t
        instance["t"] = t
        instance["p"] = p 

        wSize = 3
        step = 1

        model = buildM_Zt(instance,"RF", 18, degrad_coef)

        rslt = RelaxAndFix_column(model, wSize, step, instance)
        
        ssy = rslt["sy"]
        ssz = rslt["sz"]
        mdl = buildM_Zt(instance,"FO", 18, degrad_coef)

        rslt_rf = FixAndOptimize_column(mdl, ssy, ssz, wSize, step, instance)
    end    

    #Les informations necessaires 

    f_path = "./MILP_RESULTS"*Outputs_folds*"all_instances_result_plant_Zt_1_thread.xlsx"
    all_milp_obj = get_milp_obj_values(f_path)

    rf_all_size = Dict("5" => 2, "10" => 3, "25" => 6)
            
    rf_all_step = Dict("5" => 1, "10" => 1, "25" => 3)

    fo_all_size = Dict("5" => 3, "10" => 5, "25" => 10)
            
    fo_all_step = Dict("5" => 1, "10" => 2, "25" => 4)

    list_p = [100] 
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
                write(Output_file, "\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")
                if option_instance == "ABC"
                    write(Output_file, "\nInstance ABC")
                end
                write(Output_file, "\np = "*string(p))
                write(Output_file, "\nt = "*string(t))
                write(Output_file, "\nrfSize = "*string(rfSize))
                write(Output_file, "\nrfStep = "*string(rfStep))
                write(Output_file, "\nfoSize = "*string(foSize))
                write(Output_file, "\nfoStep = "*string(foStep))
            end

            println("rfSize = ", rfSize)
            println("rfStep = ", rfStep)
            println("foSize = ", foSize)
            println("foStep = ", foStep)
            for version in 6:6
                
                println("\t--------------------INSTANCE ", version, "------------------------\n")
                write(Output_file, "\n\n\t--------------------INSTANCE "*string(version)*"------------------------")
            
                push!(list_instances, instance*"_"*string(version))
                if option_instance == "ABC"
                    instance_f = "../instances/instances_config_1_ABC/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
                else
                    instance_f = "../instances/instances_config_1/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
                end    
                instance_dict = init.gen_instance(p,t, fp=instance_f); 
                instance_dict["P"] = 1:p;
                instance_dict["T"] = 1:t;
                instance_dict["t"] = t
                instance_dict["p"] = p 

                if cost_config == "config2"
                    temp = instance_dict["mtn_cost"]
                    instance_dict["mtn_cost"] = [temp[l]*p for l in 1:t]
                end
                if cost_config == "config3"
                    temp = instance_dict["mtn_cost"]
                    instance_dict["mtn_cost"] = [temp[l]*(p/2) for l in 1:t]
                end
                
                println("\tRELAX AND FIX ")
                write(Output_file, "\n\tRELAX AND FIX")
            
                rf_milp_limit = 180.0
                rfmodel = buildM_Zt(instance_dict,"RF", rf_milp_limit, degrad_coef)

                result_rf = RelaxAndFix_column(rfmodel, rfSize, rfStep, instance_dict)

                sx = result_rf["sx"]
                sy = result_rf["sy"]
                sz = result_rf["sz"]
                sc = result_rf["sc"]
                iterations = result_rf["iterations"]
                time_rf = result_rf["time"]
                println("\t\tIterations  = ", iterations)
                write(Output_file, "\n\t\tIterations = "*string(iterations))

                rf_obj = round(result_rf["obj"], digits = 2)
                rf_gap = round((rf_obj-milp_obj[version])/milp_obj[version]*100, digits = 2)
    
                println("\t\tObjectif = ", rf_obj)
                println("\t\tRF_Gap = ", rf_gap)
                println("\t\tRF_Time = ", time_rf)
                write(Output_file, "\n\t\tObjectif = "*string(rf_obj))
            
                push!(rfObjectifs, rf_obj)
                push!(rf_times, time_rf)
                
                println("\tFIX AND OPTIMIZE ")
                write(Output_file, "\n\tFIX AND OPTIMIZE")
                
                fo_milp_limit = 300.0
                fomodel = buildM_Zt(instance_dict,"FO", fo_milp_limit, degrad_coef)
                
                result_fo = FixAndOptimize_column(fomodel, sy, sz, foSize, foStep, instance_dict)
                sx = result_fo["sx"]
                sy = result_fo["sy"]
                sz = result_fo["sz"]
                sc = result_fo["sc"]
                iterations = result_fo["iterations"]
                time_fo = result_fo["time"]
                println("\t\t Iterations  = ", iterations)
                write(Output_file, "\n\t\tIterations = "*string(iterations))

                fo_obj = round(result_fo["obj"], digits  = 2)
                fo_gap = round((fo_obj-milp_obj[version])/milp_obj[version]*100, digits = 2)
                
                println("\t\tObjectif = ", fo_obj)
                println("\t\tFO_Gap = ", fo_gap)
                println("\t\tFO_Time = ", time_fo)
                write(Output_file, "\n\t\tObjectif = "*string(fo_obj))

                push!(foObjectifs, fo_obj)
                push!(fo_times, time_fo)     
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
                write(Output_file, "\n\n--------------------RESULTATS--------------------")
                write(Output_file, "\nMoyenne des objectifs pour le relax-and-fix = "*string(rf_obj_mean))
                write(Output_file, "\nMoyenne des gaps pour le relax-and-fix = "*string(rfg_mean))
                write(Output_file, "\nMoyenne des temps pour le relax-and-fix = "*string(rft_mean))
                write(Output_file, "\nLes objectifs avec RF :  "*string(rfObjectifs))
                write(Output_file, "\n\n\nMoyenne des objectifs pour le fix-and-optimize = "*string(fo_obj_mean))
                write(Output_file, "\nMoyenne des temps pour le fix-and-optimize = "*string(fot_mean))
                write(Output_file, "\nMoyenne des gaps pour le fix-and-optimize = "*string(fog_mean))
                write(Output_file, "\nLes objectifs avec FO :  "*string(foObjectifs))
                write(Output_file, "\nTemps total = "*string(time_total))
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
        
        if option_instance == "ABC"
            XLSX.writetable("."*Outputs_folds*"result_RFFO_plant_Zt_ABC.xlsx", dataframe1, overwrite=true)
            XLSX.writetable("."*Outputs_folds*"all_instances_result_RFFO_plant_Zt_ABC.xlsx", dataframe2, overwrite=true)
        else
            XLSX.writetable("."*Outputs_folds*"result_RFFO_plant_Zt.xlsx", dataframe1, overwrite=true)
            XLSX.writetable("."*Outputs_folds*"all_instances_result_RFFO_plant_Zt.xlsx", dataframe2, overwrite=true)
        end        
    end     

    end