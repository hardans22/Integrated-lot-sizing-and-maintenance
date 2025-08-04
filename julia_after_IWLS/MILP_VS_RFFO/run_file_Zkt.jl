pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")


function running_Zkt(model_mip_zkt, cost_config, degrad_coef, Outputs_fold, Output_file, Time_dict, H_obj_dict)
    list_p = [5, 20, 50, 100] # A MODIFIER AVANT DE LANCER DÉFINITIVEMENT
    list_t = [5, 10, 25] # A MODIFIER AVANT DE LANCER DÉFINITIVEMENT

    group_instances = []
    means_obj = []
    means_gap = []
    means_time = []
    means_nodes = []
    means_bounds = []
    H_inf_MILP = []
    H_strict_inf_MILP = []
    means_gap_H_MILP = []
    means_mtn_cost = []
    means_hld_cost = []
    means_prd_cost = []
    means_stp_cost = []

    list_instances = []
    list_obj = []
    dict_obj = Dict()
    list_gap = []
    list_time = []
    list_nodes = []
    list_bounds = []
    list_if_H_MILP = []
    list_if_H_s_MILP = []
    list_gap_H_MILP = []

    for p in list_p
        for t in list_t
            key = string(p)*"_"*string(t)
            allobj = []
            alltime = []
            allgap = []
            allnodes = []
            allbounds = []
            all_if_H_MILP = []
            all_if_H_s_MILP = []
            all_gap_H_MILP = []
            summtncost = 0
            sumhldcost = 0
            sumprdcost = 0
            sumstpcost = 0
            println("\np = ", p)
            println("\nt = ", t)
            if ChangeOutputFiles
                write(Output_file, "\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")
                println("\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")

                if option_instance == "ABC"
                    write(Output_file, "\nInstance ABC")
                end
                write(Output_file, "\np = "*string(p))
                write(Output_file, "\nt = "*string(t))
                
            end 

            instance = string(p)*"_"*string(t)
            push!(group_instances, instance)

            for version in 1:10
                push!(list_instances, instance*"_"*string(version))
                #write(Output_file, "\n----------------------------INSTANCE "*string(version)*"------------------------------------\n")
                if option_instance == "ABC"
                    file_path = "../instances/instances_config_1_ABC/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
                else
                    file_path = "../instances/instances_config_1/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
                end
                instance_dict = init.gen_instance(p,t, fp=file_path);
                println("\t ---------------INTANCE " *string(version)*"----------------") 
                P = 1:p
                T = 1:t
                instance_dict["P"] = P;
                instance_dict["T"] = T;
                instance_dict["t"] = t
                instance_dict["p"] = p
                #instance_dict["beta"] = beta #****************************IMPORTANT******************************
                if cost_config == "config2"
                    temp = instance_dict["mtn_cost"]
                    instance_dict["mtn_cost"] = [temp[l]*(p) for l in T]
                elseif cost_config == "config3"
                    temp = instance_dict["mtn_cost"]
                    instance_dict["mtn_cost"] = [temp[l]*(p/2) for l in T]
                end
                set_up_cost = instance_dict["set_up_cost"]
                variable_prod_cost = instance_dict["variable_prod_cost"]
                holding_cost = instance_dict["holding_cost"]
                mtn_cost = instance_dict["mtn_cost"]

                time_limit = round(Time_dict[key][version], digits = 4)
                println("Time_limit = ", time_limit)

                result = model_mip_zkt(instance_dict, nbr_thread, silent, time_limit, degrad_coef)
            

                x = result["x"]
                c = result["c"]
                z = result["z"]
                y = result["y"]
                
                #=
                println("y = ", y)
                println("c = ", c)
                
                println("z = ", [z[l,l] for l in T])
                
                println("z = ", z)
                #println("z = ", z)

                #println("x = ", x)
                =#

                if model_type == "INITIAL_Zt" || model_type == "INITIAL_Zkt"
                    I = result["I"]
                end
                obj = result["obj"]
                println("Objective = ", obj)
                time = result["time"]
                gap = result["gap"]
                nodes = result["nbr_nodes"]
                dual_objs = result["dual_obj"]
                if H_obj_dict[key][version] <= obj
                    push!(all_if_H_MILP, 1)
                else
                    push!(all_if_H_MILP, 0)
                end

                if H_obj_dict[key][version] < obj
                    push!(all_if_H_s_MILP, 1)
                else
                    push!(all_if_H_s_MILP, 0)
                end

                gap_H_MILP = round((H_obj_dict[key][version]-obj)/obj*100, digits = 2)

                push!(allobj, round(obj, digits = 2))
                push!(alltime, round(time, digits = 4))
                push!(allgap,round(gap, digits = 4))
                push!(allnodes, nodes)
                push!(allbounds, round(dual_objs, digits = 2))
                push!(all_gap_H_MILP,gap_H_MILP)
            
                total_mtn_cost = sum(mtn_cost[l]*z[l,l] for l in T)
            
                
                total_hld_cost = sum(sum(holding_cost[i,j] for j in k:l-1) * x[i,k,l] for i in P for k in T for l in k+1:t)
                total_stp_cost = sum(set_up_cost[i,l]*y[i,l] for i in P, l in T)
                total_obj = total_stp_cost + total_hld_cost + total_mtn_cost
                summtncost += round(total_mtn_cost, digits = 2)
                sumhldcost +=  round(total_hld_cost, digits = 2)
                #sumprdcost += round(total_prd_cost, digits = 2)
                sumstpcost += round(total_stp_cost, digits = 2)

                if ChangeOutputFiles
                    z_prime = [round(z[t,t]) for t in T]
                    write(Output_file, "\nNombre de maintenance : "*string(sum(z_prime)))
                    #write(Output_file, "\nPlan de maintenance optimal : "*string(z_prime))
                end
                #=
                nbr_setup = []
                for i in 1:p
                    push!(nbr_setup, floor(Int,sum(y[i,:])))
                end
                #println("Nombre de setup par produit : ")
                #write(Output_file, "\nNombre de setup par produit : ", string(nbr_setup))
                #println(nbr_setup)
                =#
            end

            append!(list_obj, allobj)
            append!(list_gap, allgap)
            append!(list_time, alltime)
            append!(list_nodes, allnodes)
            append!(list_bounds, allbounds)
            append!(list_if_H_MILP, all_if_H_MILP)
            append!(list_if_H_s_MILP, all_if_H_s_MILP)
            append!(list_gap_H_MILP, all_gap_H_MILP)

            m_obj = round(mean(allobj), digits = 2)
            m_gap = round(mean(allgap), digits = 4)
            m_time = round(mean(alltime), digits = 4)
            m_nodes = round(mean(allnodes), digits = 4)
            m_bounds = round(mean(allbounds), digits = 4)
            m_H_inf_MILP = sum(all_if_H_MILP)
            m_H_strict_inf_MILP = sum(all_if_H_s_MILP)
            m_gap_H_MILP = round(mean(all_gap_H_MILP), digits = 2)
            mtn_per = round(summtncost/sum(allobj)*100)
            hld_per = round(sumhldcost/sum(allobj)*100)
            prd_per = round(sumprdcost/sum(allobj)*100)
            stp_per = round(sumstpcost/sum(allobj)*100)

            push!(means_obj, m_obj)
            push!(means_gap, m_gap)
            push!(means_time, m_time)
            push!(means_nodes, m_nodes)
            push!(means_bounds, m_bounds)
            push!(means_mtn_cost, mtn_per)
            push!(means_hld_cost, hld_per)
            push!(means_prd_cost, prd_per)
            push!(means_stp_cost, stp_per)
            push!(H_inf_MILP, m_H_inf_MILP)
            push!(H_strict_inf_MILP, m_H_strict_inf_MILP)
            push!(means_gap_H_MILP, m_gap_H_MILP)
            
            println("\nMoyenne des objectifs : ", m_obj)
            println("\nMoyenne des CPU time : ", m_time)

            if ChangeOutputFiles
                write(Output_file, "\nListe des objectifs de chaque instance : "*string(allobj))
                write(Output_file, "\nMoyenne des objectifs : "*string(m_obj))
                write(Output_file, "\nListe des gaps de chaque instance : "*string(allgap))
                write(Output_file, "\nMoyenne des gaps : "*string(m_gap))
                write(Output_file, "\nListe des objective_bound de chaque instance: "*string(allbounds))
                write(Output_file, "\nMoyenne des objective_bound : "*string(m_bounds))
                write(Output_file, "\nListe des nombres de noeuds explorés pour chaque instance : "*string(allnodes))
                write(Output_file, "\nMoyenne du nombre de noeuds explorés : "*string(m_nodes))
                write(Output_file, "\nListe des temps de résolution de chaque instance : "*string(alltime))
                write(Output_file, "\nMoyenne des temps : "*string(m_time))
                write(Output_file, "\nListe des gaps H vs MILP: "*string(all_gap_H_MILP))
                write(Output_file, "\nMoyenne des gaps H vs MILP : "*string(m_gap_H_MILP))

                write(Output_file, "\n\nPourcentage des coûts : ")
                write(Output_file, "\nMaintenance : "*string(mtn_per)*"%")
                write(Output_file, "\nHolding : "*string(hld_per)*"%")
                #write(Output_file, "\nProduction : "*string(prd_per)*"%")
                write(Output_file, "\nSetup : "*string(stp_per)*"%")
                #write(Output_file, "\nTOTAL : "*string(mtn_per + hld_per + prd_per + stp_per)*"%")
                write(Output_file, "\nTOTAL : "*string(mtn_per + hld_per + stp_per)*"%")
            
            end
            dict_obj[string(p)*"_"*string(t)] = allobj
        end
    end
    if ChangeOutputFiles
        write(Output_file, "\n\n\nDictionnaire de toutes les valeurs objectives \n"*string(dict_obj))
        dataframe1 = DataFrames.DataFrame(Instances = group_instances, UB = means_obj, LB = means_bounds, Opt_Gap = means_gap, Nodes = means_nodes, Time = means_time, H_inf_MILP = H_inf_MILP, H_strict_inf_MILP = H_strict_inf_MILP, gap_H_MILP = means_gap_H_MILP, Mtn = means_mtn_cost, Hld = means_hld_cost, Prd = means_prd_cost, Stp = means_stp_cost)
        dataframe2 = DataFrames.DataFrame(Instances = list_instances, UB = list_obj, LB = list_bounds, Opt_Gap = list_gap, Nodes = list_nodes, Time = list_time, H_inf_MILP = list_if_H_MILP, H_strict_inf_MILP = list_if_H_s_MILP, gap_H_MILP = list_gap_H_MILP)
        if option_instance == "ABC"
            XLSX.writetable(Outputs_fold*"result_plant_Zkt_ABC_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_plant_Zkt_ABC_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        else
            XLSX.writetable(Outputs_fold*"result_plant_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_plant_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        end
    end 

end 