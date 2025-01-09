using JuMP, Gurobi

function model_mip_zkt(instance_dict, nbr_thread, silent, pl = false)
    P = instance_dict["P"]
    T = instance_dict["T"]
    len_T = instance_dict["t"]
    len_P = instance_dict["p"]
    set_up_cost = instance_dict["set_up_cost"]
    variable_prod_cost = instance_dict["variable_prod_cost"]
    holding_cost = instance_dict["holding_cost"]
    mtn_cost = instance_dict["mtn_cost"]
    demand = instance_dict["demand"]
    alpha = instance_dict["alpha"]
    cmax = instance_dict["cmax"]
    
    model = Model(optimizer_with_attributes(Gurobi.Optimizer, "Threads" => nbr_thread))
    @variable(model, 0 <= x[P,T])
    @variable(model, 0 <= I[P,T])
    @variable(model, 0 <= c[T])
    if pl
        @variable(model, 0 <= y[P,T] <= 1)
        @variable(model, 0 <= z[T] <=1)
    else
        @variable(model, 0 <= y[P,T] <= 1, Bin)
        @variable(model, 0 <= z[k in T, t in k:len_T] <=1, Bin)
        @variable(model, 0 <= Y[T] <=1, Bin)
        @variable(model, 0 <= w[T])
    end
    
    @constraint(model, c1[i in P], x[i,1] - I[i,1] == demand[i,1])
    
    @constraint(model, c2[i in P, t in 2:len_T], x[i,t] + I[i,t-1] - I[i,t] == demand[i,t])
    
    @constraint(model, c3[i in P, t in T], x[i,t] <= (sum(demand[i,s] for s in t:len_T))*y[i,t])
    
    @constraint(model, c4[t in T], sum(x[i,t] for i in P) <= c[t])

    
   
    @constraint(model, z[1,1] == 1)
    @constraint(model, c5[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c6[t in T], Y[t] <= sum(y[i,t] for  i in P))
    @constraint(model, c7[t in 2:len_T], w[t] <= c[t-1])
    @constraint(model, c8[t in 2:len_T], w[t] >= c[t-1] - (1-Y[t])*cmax)
    @constraint(model, c9[t in T], w[t] <= cmax*Y[t])
    @constraint(model, c10[t in 2:len_T], c[t] <= c[t-1] - w[t] + cmax*Y[t])

    @constraint(model, c11[k in T, t in k+1:len_T], z[k,t] <= z[k,k])
    @constraint(model, c12[t in T], c[t] <= cmax*(sum(alpha^(t-k)*z[k,t] for k in 1:t)) + (1-Y[t])*cmax)
    @constraint(model, c13[t in T], sum(z[k,t] for k in 1:t) <= 1)
    


    #@constraint(model, sum(set_up_cost[i,t]*y[i,t] + variable_prod_cost[i,t]*x[i,t] + holding_cost[i,t]*I[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t,t] for t in T) >= milp_obj)
    
    #@objective(model, Min, sum(set_up_cost[i,t]*y[i,t] + variable_prod_cost[i,t]*x[i,t] + holding_cost[i,t]*I[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t,t] for t in T))
    @objective(model, Min, sum(set_up_cost[i,t]*y[i,t] + holding_cost[i,t]*I[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t,t] - c[t] for t in T) )
    
    if silent
        set_silent(model)
    end 
    set_time_limit_sec(model, 7200.0)
    JuMP.optimize!(model)
    obj = objective_value(model)
    sY = JuMP.value.(Y)
    sw = JuMP.value.(w)
    sx = JuMP.value.(x)
    sI = JuMP.value.(I)
    sy = JuMP.value.(y)
    sz = JuMP.value.(z)
    sc = JuMP.value.(c)
    gap = relative_gap(model)*100
    nbr_nodes =  MOI.get(model, MOI.NodeCount())
    dual_obj = objective_bound(model)
     #=
    for i in P
        println(sum(sy[i,:]))
    end
    =# 
    nbr_set_up = []
    #println("\nMILP_obj = ", obj)
    time = solve_time(model)
    #println("Temps de résolution MILP = ", time, "s")
    
    return Dict("obj" => obj, "z" => sz, "c" => sc, "y" => sy, "Y" => sY, "w" => sw, "x" => sx, "I" => sI, "time" => time, "gap" => gap, "nbr_nodes" => nbr_nodes, "dual_obj" => dual_obj)
end



function model_mip_zt(instance_dict, nbr_thread, silent, pl = false)
    P = instance_dict["P"]
    T = instance_dict["T"]
    len_T = instance_dict["t"]
    len_P = instance_dict["p"]
    set_up_cost = instance_dict["set_up_cost"]
    variable_prod_cost = instance_dict["variable_prod_cost"]
    holding_cost = instance_dict["holding_cost"]
    mtn_cost = instance_dict["mtn_cost"]
    demand = instance_dict["demand"]
    alpha = instance_dict["alpha"]
    cmax = instance_dict["cmax"]
    
    model = Model(optimizer_with_attributes(Gurobi.Optimizer, "Threads" => nbr_thread))
    @variable(model, 0 <= x[P,T])
    @variable(model, 0 <= I[P,T])
    @variable(model, 0 <= c[T])
    if pl
        @variable(model, 0 <= y[P,T] <= 1)
        @variable(model, 0 <= z[T] <=1)
    else
        @variable(model, 0 <= y[P,T] <= 1, Bin)
        @variable(model, 0 <= z[T] <=1, Bin)
        @variable(model, 0 <= Y[T] <=1, Bin)

    end
    
    @constraint(model, c1[i in P], x[i,1] - I[i,1] == demand[i,1])
    
    @constraint(model, c2[i in P, t in 2:len_T], x[i,t] + I[i,t-1] - I[i,t] == demand[i,t])
    
    @constraint(model, c3[i in P, t in T], x[i,t] <= (sum(demand[i,s] for s in t:len_T))*y[i,t])
    
    @constraint(model, c4[t in T], sum(x[i,t] for i in P) <= c[t])

    #@constraint(model, c8[i in P, t in T], y[i,t] == 1)
    if silent
        set_silent(model)
    end 
    #=
    #@constraint(model, z[1] == 1)
    @constraint(model, c5[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c10[t in T], Y[t] <= sum(y[i,t] for  i in P))
    @constraint(model, c7[t in 1:len_T-1], w[t] <= c[t])
    @constraint(model, c8[t in 1:len_T-1], w[t] >= c[t] - (1-Y[t])*cmax)
    @constraint(model, c11[t in T], w[t] <= cmax*Y[t])
    @constraint(model, c6[t in 1:len_T-1], c[t+1] <= c[t] - w[t] + cmax*Y[t])
    @constraint(model, c12[t in 1:len_T-1], c[t+1] <= c[t] - w[t] + cmax*Y[t])
    @constraint(model, c9[t in T], c[t] <= cmax)
    @constraint(model, c[1] <= cmax*z[1])
    =#
    @constraint(model, c5[i in P, t in T], y[i,t] <= Y[t])
    @constraint(model, c6[t in T], Y[t] <= sum(y[i,t] for  i in P))
    
    @constraint(model, c[1] <= cmax*z[1])
    @constraint(model, c7[t in T], c[t] <= cmax)
    @constraint(model, c8[t in 1:len_T-1], c[t+1] <= alpha*c[t] + cmax*z[t+1] + cmax*(1-Y[t]))
    @constraint(model, c9[t in 1:len_T-1], c[t+1] <= c[t] + cmax*z[t+1] + cmax*Y[t])
    
    
    #@objective(model, Min, sum(set_up_cost[i,t]*y[i,t] + variable_prod_cost[i,t]*x[i,t] + holding_cost[i,t]*I[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t] for t in T))
    @objective(model, Min, sum(set_up_cost[i,t]*y[i,t] + holding_cost[i,t]*I[i,t] for i in P, t in T) + sum(mtn_cost[t]*z[t] for t in T))
    
    if silent
        set_silent(model)
    end 
    set_time_limit_sec(model, 7200.0)
    JuMP.optimize!(model)
    obj = objective_value(model)
    sY = JuMP.value.(Y)
    sx = JuMP.value.(x)
    sI = JuMP.value.(I)
    sy = JuMP.value.(y)
    sz = JuMP.value.(z)
    sc = JuMP.value.(c)
    gap = relative_gap(model)*100
    nbr_nodes =  MOI.get(model, MOI.NodeCount())
    dual_obj = objective_bound(model)

     #=
    for i in P
        println(sum(sy[i,:]))
    end
    =# 
    nbr_set_up = []
    #println("\nMILP_obj = ", obj)
    time = solve_time(model)
    #println("Temps de résolution MILP = ", time, "s")
    
    return Dict("obj" => obj, "z" => sz, "c" => sc, "y" => sy, "Y" => sY, "x" => sx, "I" => sI, "time" => time, "gap" => gap, "nbr_nodes" => nbr_nodes, "dual_obj" => dual_obj)
end





function build_model(instance_dict, cst)
    P = instance_dict["P"]
    T = instance_dict["T"]
    len_T = instance_dict["t"]
    len_P = instance_dict["p"]
    demand = instance_dict["demand"]
    variable_prod_cost = instance_dict["variable_prod_cost"]
    holding_cost = instance_dict["holding_cost"]
    mtn_cost = instance_dict["mtn_cost"]
    model = Model(CPLEX.Optimizer)
    cmax = instance_dict["cmax"]
    #=
    c_prime = 0
    cstf = maximum(mtn_cost)/(len_T)
    beta = cstf
    alpha = cstf/2
    model[:z_prime] = @variable(model, 0 <= z_prime)
    model[:z] = @variable(model, 0 <= z)
    =#
    model[:x] = @variable(model, 0 <= x[P,T])

    model[:I] = @variable(model, 0 <= I[P,T])
    
    model[:u] = @variable(model, 0<= u[T])
    
    @constraint(model, c1[i in P], x[i,1] - I[i,1] == demand[i,1])
    
    @constraint(model, c2[i in P, t in 2:len_T], x[i,t] + I[i,t-1] - I[i,t] == demand[i,t])

    model[:c3] = @constraint(model, c3[i in P, t in T], x[i,t] <= 1)

    model[:c4] = @constraint(model, c4[t in T], sum(x[i,t] for i in P) - u[t] <= 1)
    #=
    model[:c5] = @constraint(model, c5, sum(u[t] for t in T) -  z_prime  <= c_prime)
    
    @constraint(model, c6, z >= alpha*(sum(u[t] for t in T)) + beta*z_prime)
    =#

    obj = sum(variable_prod_cost[i,t]*x[i,t] + holding_cost[i,t]*I[i,t] for i in P, t in T)

    #=
    cst = maximum(mtn_cost)/(len_T^2)
    cst = (minimum(variable_prod_cost) + minimum(holding_cost))/2
    =#
    obj += sum(cst*u[t] for t in T)
    
    #obj += z

    @objective(model, Min, obj)
    
    return model
    
end

function resolve_CLSP(model,sy,sc,instance_dict)
    P = instance_dict["P"]
    T = instance_dict["T"]
    len_T = instance_dict["t"]
    variable_prod_cost = instance_dict["variable_prod_cost"]
    holding_cost = instance_dict["holding_cost"]
    demand = instance_dict["demand"]
    #Variables
    x = model[:x]
    I = model[:I]
    u = model[:u]
    #=
    z = model[:z]
    z_prime = model[:z_prime]
    c5 = model[:c5]
    =#
    #Contraintes
    c3 = model[:c3]
    c4 = model[:c4]
    #=
    for i in P
        temp = sum(demand[i,:])
        for t in T
            set_normalized_rhs(c3[i,t], temp*sy[i,t])
            temp -= demand[i,t]
        end 
    end

    for t in T 
        set_normalized_rhs(c4[t], sc[t])
    end
    =#
    for t in T
        for i in P
            temp = (sum(demand[i,s] for s in t:len_T))*sy[i,t]
            set_normalized_rhs(c3[i,t], temp)
        end 
        set_normalized_rhs(c4[t], sc[t])
    end 
    
    #set_normalized_rhs(c5, c_prime)
    
    #print(model)
    set_silent(model)
    JuMP.optimize!(model)

    su = JuMP.value.(u)
    sx = JuMP.value.(x)
    sI = JuMP.value.(I)
    #=
    z = JuMP.value(z)
    z_prime = JuMP.value(z_prime)
    =#
    clsp_obj = objective_value(model)
    return Dict("x" => sx, "I" => sI, "u" => su, "clsp_obj" => clsp_obj, "model" => model) 
    

end
