using PyCall, Statistics, DataFrames, XLSX


pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")


function running(model_type, cost_config, degrad_coef, nbr_p, Outputs_folds, Output_file)

    list_p = [nbr_p]   # A MODIFIER AVANT DE LANCER DÉFINITIVEMENT
    list_t = [5, 10, 25]   # A MODIFIER AVANT DE LANCER DÉFINITIVEMENT

    group_instances = []
    means_obj = []
    means_gap = []
    means_time = []
    means_nodes = []
    means_bounds = []
    nbr_opt = []
    means_nbr_mtn = []
    means_nbr_pd_stp = []
    means_nbr_pd_wo_mtn = []
    means_mtn_cost = []
    means_hld_cost = []
    means_stp_cost = []

    list_instances = []
    list_obj = []
    dict_obj = Dict()
    list_gap = []
    list_time = []
    list_nodes = []
    list_bounds = []
    list_if_opt = []
    list_nbr_mtn = []
    list_nbr_pd_stp = []
    list_nbr_pd_wo_mtn = []
    list_mtn_cost = []
    list_hld_cost = []
    list_stp_cost = []
    
    for p in list_p
        for t in list_t
            key = string(p)*"_"*string(t)
            allobj = []
            alltime = []
            allgap = []
            allnodes = []
            allbounds = []
            all_nbr_mtn = []
            all_nbr_pd_stp = []
            all_nbr_pd_wo_mtn = []
            all_if_opt = []
            all_mtn_cost = []
            all_hld_cost = []
            all_stp_cost = []
            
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
                C_max = instance_dict["C_max"]
                if cost_config == "config2"
                    temp = instance_dict["mtn_cost"]
                    instance_dict["mtn_cost"] = [temp[l]*(p) for l in T]
                elseif cost_config == "config3"
                    temp = instance_dict["mtn_cost"]
                    instance_dict["mtn_cost"] = [temp[l]*(p/2) for l in T]
                end
                stp_cost = instance_dict["set_up_cost"]
                hld_cost = instance_dict["holding_cost"]
                mtn_cost = instance_dict["mtn_cost"]

                #EXÉCUTION DU MODEL 
                time_limit = 7200.0
                println("Time_limit = ", time_limit)
                if model_type == "PLANT_Zt"
                    result = model_mip_zt(instance_dict, nbr_thread, silent, time_limit, degrad_coef)
                elseif model_type == "PLANT_Zkt"
                    result = model_mip_zkt(instance_dict, nbr_thread, silent, time_limit, degrad_coef)
                end

                #EXTRACTION ET EXPLOITATION DU RÉSULTATS
                x = result["x"]
                c = result["c"]
                sz = result["z"]
                y = result["y"]
                
                obj = result["obj"]
                println("Objective = ", round(obj, digits = 2))
                time = result["time"]
                println("CPU_Time = ", round(time, digits = 4))
                gap = result["gap"]
                println("Opt_Gap = ", round(gap, digits = 4))
                nodes = result["nbr_nodes"]
                dual_objs = result["dual_obj"]
                if gap < 0.01
                    push!(all_if_opt, 1)
                else
                    push!(all_if_opt, 0)
                end
                
                if model_type == "PLANT_Zkt"
                    z = [sz[l,l] for l in 1:t]
                elseif model_type == "PLANT_Zt"
                    z = sz
                end

                nbr_mtn = sum(z)   #ON COMPTE LE NOMBRE DE MAINTENANCE SUR L'HORIZON 
                
                nbr_pd_stp = 0
                compt = 0
                nbr_pd_wo_mtn = 0
                
                #ON COMPTE LE NOMBRE DE PÉRIODE DANS LAQUELLE ON EFFECTUE AU MOINS UN SETUP (nbr_pd_stp)
                #ON COMPTE AUSSI LE NOMBRE DE PERIODE MAX SANS EFFECTUER UNE MAINTENANCE (nbr_pd_wo_mtn)
                for j in 1:t
                    if sum(y[:,j]) >= 1
                        nbr_pd_stp += 1
                    end

                    if z[j] == 1
                        compt = 0
                    else
                        compt += 1
                    end
                    
                    if compt > nbr_pd_wo_mtn
                        nbr_pd_wo_mtn = compt
                    end
                end

                #ON CALCULE LE POURCENTAGE DE CHAQUE TYPE DE COÛT
                mtn_cost_per = round(sum(mtn_cost[l]*z[l] for l in T)/obj*100, digits = 2)
                hld_cost_per = round(sum(sum(hld_cost[i,j] for j in k:l-1) * x[i,k,l] for i in P for k in T for l in k+1:t)/obj*100, digits = 2)
                stp_cost_per = round(sum(stp_cost[i,l]*y[i,l] for i in P, l in T)/obj*100, digits = 2)
                
                push!(allobj, round(obj, digits = 2))
                push!(alltime, round(time, digits = 4))
                push!(allgap,round(gap, digits = 4))
                push!(allnodes, nodes)
                push!(all_nbr_mtn, nbr_mtn)
                push!(all_nbr_pd_stp, nbr_pd_stp)
                push!(all_nbr_pd_wo_mtn, nbr_pd_wo_mtn)
                push!(allbounds, round(dual_objs, digits = 2))
                push!(all_mtn_cost, round(mtn_cost_per, digits = 2))
                push!(all_hld_cost, round(hld_cost_per, digits = 2))
                push!(all_stp_cost, round(stp_cost_per, digits = 2))
                              
                if ChangeOutputFiles
                    write(Output_file, "\nNombre de maintenance : "*string(nbr_mtn))
                end
                
            end

            append!(list_obj, allobj)
            append!(list_gap, allgap)
            append!(list_time, alltime)
            append!(list_nodes, allnodes)
            append!(list_bounds, allbounds)
            append!(list_if_opt, all_if_opt)
            append!(list_nbr_mtn, all_nbr_mtn)
            append!(list_nbr_pd_stp, all_nbr_pd_stp)
            append!(list_nbr_pd_wo_mtn, all_nbr_pd_wo_mtn)
            append!(list_mtn_cost, all_mtn_cost)
            append!(list_hld_cost, all_hld_cost)
            append!(list_stp_cost, all_stp_cost)
            
            #ON CALCULE LA MOYENNE SUR LES 10 INSTANCES RÉSOLUES 
            m_obj = round(mean(allobj), digits = 2)
            m_gap = round(mean(allgap), digits = 4)
            m_time = round(mean(alltime), digits = 4)
            m_nodes = round(mean(allnodes), digits = 2)
            m_bounds = round(mean(allbounds), digits = 2)
            s_nbr_opt = sum(all_if_opt)
            m_nbr_mtn = round(mean(all_nbr_mtn))
            m_nbr_pd_stp = round(mean(all_nbr_pd_stp))
            m_nbr_pd_wo_mtn = round(mean(all_nbr_pd_wo_mtn))
            m_mtn_per = round(mean(all_mtn_cost), digits = 2)
            m_hld_per = round(mean(all_hld_cost), digits = 2)
            m_stp_per = round(mean(all_stp_cost), digits = 2)

            push!(means_obj, m_obj)
            push!(means_gap, m_gap)
            push!(means_time, m_time)
            push!(means_nodes, m_nodes)
            push!(means_bounds, m_bounds)
            push!(means_nbr_mtn, m_nbr_mtn)
            push!(means_nbr_pd_stp, m_nbr_pd_stp)
            push!(means_nbr_pd_wo_mtn, m_nbr_pd_wo_mtn)
            push!(means_mtn_cost, m_mtn_per)
            push!(means_hld_cost, m_hld_per)
            push!(means_stp_cost, m_stp_per)
            push!(nbr_opt, s_nbr_opt)
            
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
                write(Output_file, "\nNombre de solution optimal: "*string(s_nbr_opt))
                
                write(Output_file, "\n\nPourcentage des coûts : ")
                write(Output_file, "\nMaintenance : "*string(m_mtn_per)*"%")
                write(Output_file, "\nHolding : "*string(m_hld_per)*"%")
                write(Output_file, "\nSetup : "*string(m_stp_per)*"%")
                write(Output_file, "\nTOTAL : "*string(m_mtn_per + m_hld_per + m_stp_per)*"%")
            end
            dict_obj[string(p)*"_"*string(t)] = allobj
        end
    end
    if ChangeOutputFiles
        write(Output_file, "\n\n\nDictionnaire de toutes les valeurs objectives \n"*string(dict_obj))
        dataframe1 = DataFrames.DataFrame(Instances = group_instances, UB = means_obj, LB = means_bounds, Opt_Gap = means_gap, Nodes = means_nodes, 
                                          Time = means_time, Nbr_Opt = nbr_opt, Nbr_mtn = means_nbr_mtn, Nbr_pd_wo_mtn = means_nbr_pd_wo_mtn, 
                                          Nbr_period_stp = means_nbr_pd_stp, Mtn_per = means_mtn_cost, Hld_per= means_hld_cost, Stp_per = means_stp_cost)
        
        dataframe2 = DataFrames.DataFrame(Instances = list_instances, UB = list_obj, LB = list_bounds, Opt_Gap = list_gap, Nodes = list_nodes, 
                                          Time = list_time, If_Opt = list_if_opt, Nbr_mtn = list_nbr_mtn, Nbr_pd_wo_mtn = list_nbr_pd_wo_mtn,
                                          Nbr_period_stp = list_nbr_pd_stp, Mtn_per = list_mtn_cost, Hld_per = list_hld_cost, Stp_per = list_stp_cost)

        if model_type == "PLANT_Zt"
            XLSX.writetable(Outputs_fold*"result_plant_Zt_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_plant_Zt_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        elseif model_type == "PLANT_Zkt"
            XLSX.writetable(Outputs_fold*"result_plant_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_plant_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        end
    end 
end 
