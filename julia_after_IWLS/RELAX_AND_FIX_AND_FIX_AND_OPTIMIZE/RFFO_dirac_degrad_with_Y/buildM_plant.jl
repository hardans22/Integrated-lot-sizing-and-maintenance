using JuMP, Gurobi, LinearAlgebra

function buildM_Zt(instance_dict, rf_or_fo, milp_limit, degrad_coef)
    #=
        Construction d'un modèle qui est 
        réutilisé dans la suite. Il existe 
        deux options lors de la création du 
        modele : RF et RF (voir dans la suite).
    =#
    P = instance_dict["P"] #Ensemble d'items
    T = instance_dict["T"] #Ensemble de périodes
    len_T = instance_dict["t"] #Nombre de période 
    len_P = instance_dict["p"] 
    demand = instance_dict["demand"] #Matrice des demandes par item et par période
    holding_cost = instance_dict["holding_cost"] #Matrice des coûts de stackoge par item et par période
    set_up_cost = instance_dict["set_up_cost"] #Matrice des mise en route par item et par période
    mtn_cost = instance_dict["mtn_cost"] #Matrice des coûts de maintenance par période
    alpha = instance_dict["alpha"]  #Coefficient de réduction de  capacité 
    C_max = instance_dict["C_max"]  #Capacité maximale de la machine
    gamma = degrad_coef["gamma"]
    delta= degrad_coef["delta"]
    C_low = delta*C_max
    
    model = Model(optimizer_with_attributes(Gurobi.Optimizer, "Threads" => 1))
    #model = Model(CPLEX.Optimizer)
    #set_optimizer_attribute(model, "CPXPARAM_Threads", 1)

    #Les variables

    model[:x] = @variable(model, 0 <= x[i in P, k in T, t in k:len_T])
    model[:c] = @variable(model, 0 <= c[T])
    model[:Y] = @variable(model, 0 <= Y[T] <=1, Bin)


    if rf_or_fo == "RF"
        model[:y] = @variable(model, 0 <= y[P,T] <= 1)
        model[:z] = @variable(model, 0 <= z[T] <= 1)
    elseif rf_or_fo == "FO"
        model[:y] = @variable(model, 0 <= y[P,T], Bin)
        model[:z] = @variable(model, 0 <= z[T], Bin)
    end

    #Les contraintes

    @constraint(model, c1[i in P, t in T], sum(x[i,k,t] for k in 1:t) == demand[i,t])
    @constraint(model, c2[i in P, k in T, t in k:len_T], x[i,k,t] <= demand[i,t]*y[i,k])
    model[:c4] = @constraint(model, c4[t in T], sum(x[i,t,j] for i in P, j in t:len_T) <= c[t])
    
    @constraint(model, c3[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c5[t in T], Y[t] <= sum(y[i,t] for  i in P))

    @constraint(model, c6, c[1] <= C_max*z[1])    
    @constraint(model, c7[t in T], c[t] <= C_max)
   
    @constraint(model, c8[t in 1:len_T-1], c[t+1] <= sum(z[k] for k in  max(1,t+1-gamma):t)*C_max + C_low + C_max*z[t+1] + C_max*(1-Y[t]))
    @constraint(model, c9[t in 1:len_T-1], c[t+1] <= c[t] + C_max*z[t+1] + C_max*Y[t])
    

    #objective
   
    @objective(model, Min, sum(sum(holding_cost[i,j] for j in k:t-1) * x[i,k,t] for i in P, k in T, t in k:len_T)  + sum(set_up_cost[i,t]*y[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t] for t in T))

    set_time_limit_sec(model, milp_limit)
    
    return model
end

function buildM_Zkt(instance_dict,rf_or_fo, milp_limit, degrad_coef)
    #=
        Construction d'un modèle qui est 
        réutilisé dans la suite. Il existe 
        deux options lors de la création du 
        modele : RF et RF (voir dans la suite).
    =#
    P = instance_dict["P"] #Ensemble d'items
    T = instance_dict["T"] #Ensemble de périodes
    len_T = instance_dict["t"] #Nombre de période 
    len_P = instance_dict["p"] 
    demand = instance_dict["demand"] #Matrice des demandes par item et par période
    variable_prod_cost = instance_dict["variable_prod_cost"] #Matrice des coûts variable de production par item et par période
    holding_cost = instance_dict["holding_cost"] #Matrice des coûts de stackoge par item et par période
    set_up_cost = instance_dict["set_up_cost"] #Matrice des mise en route par item et par période
    mtn_cost = instance_dict["mtn_cost"] #Matrice des coûts de maintenance par période
    C_max = instance_dict["C_max"]  #Capacité maximale de la machine
    gamma = degrad_coef["gamma"]
    delta= degrad_coef["delta"]
    C_low = delta*C_max

    model = Model(optimizer_with_attributes(Gurobi.Optimizer, "Threads" => 1))
    #model = Model(CPLEX.Optimizer)
    #set_optimizer_attribute(model, "CPXPARAM_Threads", 1)

    #Les variables
    model[:x] = @variable(model, 0 <= x[i in P, k in T, t in k:len_T])
    model[:c] = @variable(model, 0 <= c[T])
    model[:Y] = @variable(model, 0 <= Y[T] <=1, Bin)

    if rf_or_fo == "RF"
        model[:y] = @variable(model, 0 <= y[P,T] <= 1)
        model[:z] = @variable(model, 0 <= z[i in T, j in i:len_T] <=1)
    elseif rf_or_fo == "FO"
        model[:y] = @variable(model, 0 <= y[P,T], Bin)
        model[:z] = @variable(model, 0 <= z[i in T, j in i:len_T] <=1, Bin)
    end

    #Les contraintes

    @constraint(model, c1[i in P, t in T], sum(x[i,k,t] for k in 1:t) == demand[i,t])
    @constraint(model, c2[i in P, k in T, t in k:len_T], x[i,k,t] <= demand[i,t]*y[i,k])
    model[:c4] = @constraint(model, c4[t in T], sum(x[i,t,j] for i in P, j in t:len_T) <= c[t])

    @constraint(model, c3[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c5[t in T], Y[t] <= sum(y[i,t] for  i in P))

    @constraint(model, c6, c[1] <= C_max*z[1,1])
    @constraint(model, c7[t in T], c[t] <= C_max)
    @constraint(model, c8[k in T, t in k+1:len_T], z[k,t] <= z[k,k])
    @constraint(model, c9[t in T], sum(z[k,t] for k in 1:t) == 1)
    
    @constraint(model, c10[t in 1:len_T-1], c[t+1] <= C_low + (C_max- C_low)*sum(z[k,t+1] for k in max(1,t+1-gamma):t) + C_max*z[t+1,t+1] + C_max*(1-Y[t]))
    @constraint(model, c11[t in 1:len_T-1], c[t+1] <= c[t] + C_max*z[t+1,t+1] + C_max*Y[t])

    @objective(model, Min, sum(sum(holding_cost[i,j] for j in k:t-1) * x[i,k,t] for i in P, k in T, t in k:len_T) + sum(set_up_cost[i,t]*y[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t,t] for t in T))
    
    set_time_limit_sec(model, milp_limit)
    
    return model
end
