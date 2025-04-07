using JuMP, Gurobi

function model_mip_zkt(instance_dict, nbr_thread, silent, time_limit, degrad_coef)
    P = instance_dict["P"]
    T = instance_dict["T"]
    len_T = instance_dict["t"]
    len_P = instance_dict["p"]
    set_up_cost = instance_dict["set_up_cost"]
    variable_prod_cost = instance_dict["variable_prod_cost"]
    holding_cost = instance_dict["holding_cost"]
    mtn_cost = instance_dict["mtn_cost"]
    demand = instance_dict["demand"]
    gamma = degrad_coef["gamma"]
    delta = degrad_coef["delta"]
    C_max = instance_dict["C_max"]
    C_low = delta*C_max
    
    model = Model(optimizer_with_attributes(Gurobi.Optimizer, "Threads" => nbr_thread))
    @variable(model, 0 <= x[i in P, k in T, t in k:len_T])
    @variable(model, 0 <= c[T])
    @variable(model, 0 <= y[P,T] <= 1, Bin)
    @variable(model, 0 <= z[k in T, t in k:len_T] <=1, Bin)
    @variable(model, 0 <= Y[T] <=1, Bin)

    
    @constraint(model, c1[i in P, t in T], sum(x[i,k,t] for k in 1:t) == demand[i,t])
    @constraint(model, c2[i in P, k in T, t in k:len_T], x[i,k,t] <= demand[i,t]*y[i,k])
    @constraint(model, c3[t in T], sum(x[i,t,j] for i in P, j in t:len_T) <= c[t])

    @constraint(model, c4[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c5[t in T], Y[t] <= sum(y[i,t] for  i in P))

    @constraint(model, c6, c[1] <= C_max*z[1,1])
    @constraint(model, c7[t in T], c[t] <= C_max)
    @constraint(model, c8[k in T, t in k+1:len_T], z[k,t] <= z[k,k])
    @constraint(model, c9[t in T], sum(z[k,t] for k in 1:t) == 1)
    
    @constraint(model, c10[t in 1:len_T-1], c[t+1] <= C_low + (C_max- C_low)*sum(z[k,t+1] for k in max(1,t+1-gamma):t) + C_max*z[t+1,t+1] + C_max*(1-Y[t]))
    @constraint(model, c11[t in 1:len_T-1], c[t+1] <= c[t] + C_max*z[t+1,t+1] + C_max*Y[t])

    @objective(model, Min, sum(sum(holding_cost[i,j] for j in k:t-1) * x[i,k,t] for i in P, k in T, t in k:len_T) + sum(set_up_cost[i,t]*y[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t,t] for t in T))
    

    if silent
        set_silent(model)
    end 
    set_time_limit_sec(model, time_limit)
    set_optimizer_attribute(model, "MIPFocus", 1)      
    JuMP.optimize!(model)
    obj = objective_value(model)
    sx = JuMP.value.(x)
    sy = JuMP.value.(y)
    sY = JuMP.value.(Y)
    sz = JuMP.value.(z)
    sc = JuMP.value.(c)
    gap = relative_gap(model)*100
    nbr_nodes =  MOI.get(model, MOI.NodeCount())
    dual_obj = objective_bound(model)
    time = solve_time(model)
    
    return Dict("obj" => obj, "z" => sz, "c" => sc, "y" => sy, "Y" => sY, "x" => sx, "time" => time, "gap" => gap, "nbr_nodes" => nbr_nodes, "dual_obj" => dual_obj)
end




function model_mip_zt(instance_dict, nbr_thread, silent, time_limit, degrad_coef)
    P = instance_dict["P"]
    T = instance_dict["T"]
    len_T = instance_dict["t"]
    set_up_cost = instance_dict["set_up_cost"]
    variable_prod_cost = instance_dict["variable_prod_cost"]
    holding_cost = instance_dict["holding_cost"]
    mtn_cost = instance_dict["mtn_cost"]
    demand = instance_dict["demand"]
    gamma = degrad_coef["gamma"]
    delta = degrad_coef["delta"]
    C_max = instance_dict["C_max"]
    C_low = delta*C_max
    

    model = Model(optimizer_with_attributes(Gurobi.Optimizer, "Threads" => nbr_thread))
    @variable(model, 0 <= x[i in P, k in T, t in k:len_T])
    @variable(model, 0 <= c[T])
    @variable(model, 0 <= y[P,T] <= 1, Bin)
    @variable(model, 0 <= z[T] <=1, Bin)
    @variable(model, 0 <= Y[T] <=1, Bin)
        
    
    @constraint(model, c1[i in P, t in T], sum(x[i,k,t] for k in 1:t) == demand[i,t])
    @constraint(model, c2[i in P, k in T, t in k:len_T], x[i,k,t] <= demand[i,t]*y[i,k])
    @constraint(model, c3[t in T], sum(x[i,t,j] for i in P, j in t:len_T) <= c[t])

    @constraint(model, c4[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c5[t in T], Y[t] <= sum(y[i,t] for  i in P))

    @constraint(model, c6, c[1] <= C_max*z[1])
    @constraint(model, c7[t in T], c[t] <= C_max) ; 
    @constraint(model, c8[t in 1:len_T-1], c[t+1] <= sum(z[k] for k in  max(1,t+1-gamma):t)*C_max + C_low + C_max*z[t+1] + C_max*(1-Y[t]))
    @constraint(model, c9[t in 1:len_T-1], c[t+1] <= c[t] + C_max*z[t+1] + C_max*Y[t])
    
    @objective(model, Min, sum(sum(holding_cost[i,j] for j in k:t-1) * x[i,k,t] for i in P, k in T, t in k:len_T) + sum(set_up_cost[i,t]*y[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t] for t in T))
    
    if silent
        set_silent(model)
    end 
    set_time_limit_sec(model, time_limit)
    set_optimizer_attribute(model, "MIPFocus", 1)      
    JuMP.optimize!(model)
    obj = objective_value(model)
    sx = JuMP.value.(x)
    sy = JuMP.value.(y)
    sY = JuMP.value.(Y)
    sz = JuMP.value.(z)
    sc = JuMP.value.(c)
    gap = relative_gap(model)*100
    nbr_nodes =  MOI.get(model, MOI.NodeCount())
    dual_obj = objective_bound(model)
    time = solve_time(model)
    
    return Dict("obj" => obj, "z" => sz, "c" => sc, "y" => sy, "Y" => sY, "x" => sx, "time" => time, "gap" => gap, "nbr_nodes" => nbr_nodes, "dual_obj" => dual_obj)
end
