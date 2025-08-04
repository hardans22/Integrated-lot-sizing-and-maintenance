using PyCall, Statistics, DataFrames, XLSX


pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")

include("model_plant.jl")

#include("model_initial.jl")


option_instance = ""
nbr_thread = 1
silent = true
ChangeOutputFiles = true

model_type = "PLANT_Zkt"

cost_config = ARGS[1]
gamma = parse(Int64, ARGS[2])
delta = parse(Float64, ARGS[3])
nbr_p = parse(Int, ARGS[4])


if cost_config == "config1"
    first_fold = "./MTN-COST-CONFIG-1/"
elseif cost_config == "config2"
    first_fold = "./MTN-COST-CONFIG-2/"
elseif cost_config == "config3"
    first_fold = "./MTN-COST-CONFIG-3/"
end 

if gamma == 2
    second_fold = "Outputs_gamma_2/"
elseif gamma == 3
    second_fold = "Outputs_gamma_3/"
elseif gamma == 5
    second_fold = "Outputs_gamma_5/"
end

if nbr_p == 5
    third_fold = "Items_5/"
elseif nbr_p == 20
    third_fold = "Items_20/"
elseif nbr_p == 50
    third_fold = "Items_50/"
elseif nbr_p == 100
    third_fold = "Items_100/"
end

if delta == 0.1
    Outputs_fold = first_fold*second_fold*"Outputs_delta_0.1/"*third_fold
elseif delta == 0.3
    Outputs_fold = first_fold*second_fold*"Outputs_delta_0.3/"*third_fold
elseif delta == 0.5
    Outputs_fold = first_fold*second_fold*"Outputs_delta_0.5/"*third_fold
end

if ChangeOutputFiles
    if option_instance == "ABC"
        if model_type == "INITIAL_Zkt"
            path_file = Outputs_fold*"result_milp_Zkt_ABC_"*string(nbr_thread)*"_thread.txt"
        elseif model_type == "PLANT_Zkt"
            path_file = Outputs_fold*"result_plant_Zkt_ABC_"*string(nbr_thread)*"_thread.txt"
        end
    else
        if model_type == "INITIAL_Zkt"
            path_file = Outputs_fold*"result_milp_Zkt_"*string(nbr_thread)*"_thread.txt"
        elseif model_type == "PLANT_Zkt"
            path_file = Outputs_fold*"result_plant_Zkt_"*string(nbr_thread)*"_thread.txt"
        end
    end
    file = open(path_file, "w") 

    if model_type == "INITIAL_Zkt"
        println("MODEL INITIAL Z_KT WITH ", nbr_thread, " THREADS")
        write(file, "MODEL INITIAL Z_KT WITH "*string(nbr_thread)*" THREADS")
    elseif model_type == "PLANT_Zkt"
        println("MODEL PLANT Z_KT WITH ", nbr_thread, " THREADS")
        write(file, "MODEL PLANT Z_kT WITH "*string(nbr_thread)*" THREADS")
    end
    write(file, "\nGAMMA = "*string(gamma))
    write(file, "\nDELTA = "*string(delta))

    if option_instance == "ABC"
        write(file, "\n INSTANCE ABC")
    else
        write(file, "\n INSTANCE CLASSIQUE")
    end

    if cost_config == "config2"
        write(file, "\n MAINTENANCE COST CONFIG 2 ")
    elseif cost_config == "config3"
        write(file, "\n MAINTENANCE COST CONFIG 3 ")
    else
        write(file, "\nMAINTENANCE COST CONFIG 1: (Coût de maintenance et de setup dans le même intervalle) ")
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

list_p = [nbr_p]
list_t = [5, 10, 25]
group_instances = []
means_obj = []
means_gap = []
means_time = []
means_nodes = []
means_bounds = []
nbr_opt = []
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
list_if_opt = []

for p in list_p
    for t in list_t
        allobj = []
        alltime = []
        allgap = []
        allnodes = []
        allbounds = []
        all_if_opt = []
        summtncost = 0
        sumhldcost = 0
        sumprdcost = 0
        sumstpcost = 0
        println("\np = ", p)
        println("\nt = ", t)
        if ChangeOutputFiles
            write(file, "\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")
            println("\n-------------------------------NOUVELLE TAILLE D'INSTANCES-------------------------")

            if option_instance == "ABC"
                write(file, "\nInstance ABC")
            end
            write(file, "\np = "*string(p))
            write(file, "\nt = "*string(t))
            
        end 

        instance = string(p)*"_"*string(t)
        push!(group_instances, instance)

        for version in 1:10
            push!(list_instances, instance*"_"*string(version))
            #write(file, "\n----------------------------INSTANCE "*string(version)*"------------------------------------\n")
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


            result = model_mip_zkt(instance_dict, nbr_thread, silent, gamma, delta)
        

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
            if gap < 0.01
                push!(all_if_opt, 1)
            else
                push!(all_if_opt, 1)
            end
            push!(allobj, round(obj, digits = 2))
            push!(alltime, round(time, digits = 4))
            push!(allgap,round(gap, digits = 4))
            push!(allnodes, nodes)
            push!(allbounds, round(dual_objs, digits = 2))
        
            total_mtn_cost = sum(mtn_cost[l]*z[l,l] for l in T)
        
            if model_type == "INITIAL_Zt" ||  model_type == "INITIAL_Zkt"      
                total_hld_cost = sum(holding_cost[i,l]*I[i,l] for i in P, l in T)
                #total_prd_cost = sum(variable_prod_cost[i,l]*x[i,l] for i in P, l in T)
            elseif model_type == "PLANT_Zt" ||  model_type == "PLANT_Zkt"      
                total_hld_cost = sum(sum(holding_cost[i,j] for j in k:l-1) * x[i,k,l] for i in P for k in T for l in k+1:t)
                #total_prd_cost = sum(variable_prod_cost[i,k]*x[i,k,l] for i in P for k in T for l in k:t)
            end
            total_stp_cost = sum(set_up_cost[i,l]*y[i,l] for i in P, l in T)
            total_obj = total_stp_cost + total_hld_cost + total_mtn_cost
            summtncost += round(total_mtn_cost, digits = 2)
            sumhldcost +=  round(total_hld_cost, digits = 2)
            #sumprdcost += round(total_prd_cost, digits = 2)
            sumstpcost += round(total_stp_cost, digits = 2)

            if ChangeOutputFiles
                z_prime = [round(z[t,t]) for t in T]
                write(file, "\nNombre de maintenance : "*string(sum(z_prime)))
                #write(file, "\nPlan de maintenance optimal : "*string(z_prime))
            end
            #=
            nbr_setup = []
            for i in 1:p
                push!(nbr_setup, floor(Int,sum(y[i,:])))
            end
            #println("Nombre de setup par produit : ")
            #write(file, "\nNombre de setup par produit : ", string(nbr_setup))
            #println(nbr_setup)
            =#
        end

        append!(list_obj, allobj)
        append!(list_gap, allgap)
        append!(list_time, alltime)
        append!(list_nodes, allnodes)
        append!(list_bounds, allbounds)
        append!(list_if_opt, all_if_opt)

        m_obj = round(mean(allobj), digits = 2)
        m_gap = round(mean(allgap), digits = 4)
        m_time = round(mean(alltime), digits = 4)
        m_nodes = round(mean(allnodes), digits = 4)
        m_bounds = round(mean(allbounds), digits = 4)
        m_nbr_opt = sum(all_if_opt)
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
        push!(nbr_opt, m_nbr_opt)
        
        println("\nMoyenne des objectifs : ", m_obj)
        println("\nMoyenne des CPU time : ", m_time)

        if ChangeOutputFiles
            write(file, "\nListe des objectifs de chaque instance : "*string(allobj))
            write(file, "\nMoyenne des objectifs : "*string(m_obj))
            write(file, "\nListe des gaps de chaque instance : "*string(allgap))
            write(file, "\nMoyenne des gaps : "*string(m_gap))
            write(file, "\nListe des objective_bound de chaque instance: "*string(allbounds))
            write(file, "\nMoyenne des objective_bound : "*string(m_bounds))
            write(file, "\nListe des nombres de noeuds explorés pour chaque instance : "*string(allnodes))
            write(file, "\nMoyenne du nombre de noeuds explorés : "*string(m_nodes))
            write(file, "\nListe des temps de résolution de chaque instance : "*string(alltime))
            write(file, "\nMoyenne des temps : "*string(m_time))

            write(file, "\n\nPourcentage des coûts : ")
            write(file, "\nMaintenance : "*string(mtn_per)*"%")
            write(file, "\nHolding : "*string(hld_per)*"%")
            #write(file, "\nProduction : "*string(prd_per)*"%")
            write(file, "\nSetup : "*string(stp_per)*"%")
            #write(file, "\nTOTAL : "*string(mtn_per + hld_per + prd_per + stp_per)*"%")
            write(file, "\nTOTAL : "*string(mtn_per + hld_per + stp_per)*"%")
        
        end
        dict_obj[string(p)*"_"*string(t)] = allobj
    end
end
if ChangeOutputFiles
    write(file, "\n\n\nDictionnaire de toutes les valeurs objectives \n"*string(dict_obj))
    dataframe1 = DataFrames.DataFrame(Instances = group_instances, UB = means_obj, LB = means_bounds, Gap = means_gap, Nodes = means_nodes, Time = means_time, Opt = nbr_opt, Mtn = means_mtn_cost, Hld = means_hld_cost, Prd = means_prd_cost, Stp = means_stp_cost)
    dataframe2 = DataFrames.DataFrame(Instances = list_instances, UB = list_obj, LB = list_bounds, Gap = list_gap, Nodes = list_nodes, Time = list_time, Opt = list_if_opt)
    
    if model_type == "INITIAL_Zkt"
        if option_instance == "ABC"
            XLSX.writetable(Outputs_fold*"result_milp_Zkt_ABC_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_milp_Zkt_ABC_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        else
            XLSX.writetable(Outputs_fold*"result_milp_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_milp_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        end

    elseif model_type == "PLANT_Zkt"
        if option_instance == "ABC"
            XLSX.writetable(Outputs_fold*"result_plant_Zkt_ABC_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_plant_Zkt_ABC_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        else
            XLSX.writetable(Outputs_fold*"result_plant_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe1, overwrite=true)
            XLSX.writetable(Outputs_fold*"all_instances_result_plant_Zkt_"*string(nbr_thread)*"_thread.xlsx", dataframe2, overwrite=true)
        end
    end
end 
