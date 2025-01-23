using JuMP

#=
    Here, we combine maintenance variables and setup variables. 
    Maintenance variables first and setup variables behind.
    We develop relax-and-fix/fix-and-optimize with z_kt model 
    Une petite légende sur les noms des différents techniques
    RelaxAndFix et FixAndOptimize : parcours en bloc verticalement
    RelaxAndFix_0 et FixAndOptimize_0 : parcours en bloc horizontalement
    RelaxAndFix_1 et FixAndOptimize_1 : parcours en bloc par escalier 
    ou en parallélogramme (elle ne marche pas très bien)

=#


function solve_model(model, y_fix, y_mip, z_fix, z_mip, sy, sz, rf_or_fo)
    #=
        Résolution du modèle
        model : le modèle crée
        w_fix : ensemble d'indices des variables à fixer
        w_mip : ensemble d'indices des variables qui seront 
        binaires et libres dans le modèle
        sy : la matrice des décisions de mise en route 
        sz : le vecteur des décisions de maintenances
        rf_or_fo : permet de définir si c'est "RF" ou "FO"
    =# 
    #Récupération des variables dans modèle
    x = model[:x]
    y = model[:y]
    z = model[:z]
    c = model[:c]
    
    cts = []
    z_cts = []
    #Ajout des contraintes pour fixer les variables
    for elt in y_fix
        i, t = elt[1], elt[2]
        ct = @constraint(model, y[i,t] == sy[i,t])
        push!(cts,ct)  #On ajoute à la liste des contraintes 
    end

    for elt in z_fix
        k, t = elt[1], elt[2]
        ct = @constraint(model, z[k,t] == sz[k,t])
        push!(z_cts,ct)  #On ajoute à la liste des contraintes 
    end 
    
    if rf_or_fo == "RF"  #Si c'est le Relax-and-fix, on ajoute ceci
        for elt in y_mip 
            i, t = elt[1], elt[2]
            set_binary(y[i,t])
        end 

        for elt in z_mip
            k, t = elt[1], elt[2]
            set_binary(z[k,t])
        end 
    end
    
    set_silent(model)
    JuMP.optimize!(model)
    
    obj = objective_value(model)

    sx = round.(JuMP.value.(x), digits = 3)
    sy = round.(JuMP.value.(y), digits = 3)
    sz = round.(JuMP.value.(z), digits = 3)
    sc = round.(JuMP.value.(c), digits = 3)
    
    if rf_or_fo == "FO" #Suppression des contraintes si c'est le Fix-and-optimize
        for ct in cts
            delete(model, ct)
        end
        for ct in z_cts
            delete(model, ct)
        end 
    end 

    return Dict("obj" => obj, "sx" => sx, "sy" => sy, "sz" => sz, "sc" => sc, "model" => model)
end


function RelaxAndFix_column(mdl, rfSize, step, instance_dict)
    #=
        PARCOURS EN COLONNE PAR BLOC
        mdl = modèle crée 
        rfSize = Taille de la fenêtre de variable libres binaires 
        à chaque itération
        step = Nombre de nouvelle variables à ajouter
        Notons que overlap est également la proportion de nouvelles 
        variables ajoutées dans la fenêtre. Ainsi 1- overlap est la 
        proportion de variable par rapport à rf Size qui sont réoptimisées 
    =#
    begin_time = time()
    len_T = instance_dict["t"]
    T = instance_dict["T"] #Nombre de période 
    p = instance_dict["p"] #Nombrede produits 

    #Résolution du problème linéaire avec y continue
    set_silent(mdl)
    JuMP.optimize!(mdl)
    y = mdl[:y]
    z = mdl[:z]
    sy = JuMP.value.(y)
    sz = JuMP.value.(z)
    sx, sc = [], []
    obj = 0

    curseur = 1 #curseur est comme un pointeur sur l'évolution dans la matrice des variables
    #step = overlap*rfSize
    #println("step = ", step)

    #Initialisation de l'ensemble de toutes les cases de la matrices selon l'orientation choisi (windowType)
    
    #println(sol_window)
    #sol_window = order_variable(sol_window, instance_dict)
    #println(sol_window)
    z_window = [(k,t) for t in 1:rfSize for k in 1:t]
    z_fix = []
    z_mip = z_window
    z_lp = [(k,t) for t in rfSize+1:len_T for k in 1:t]
    y_window = [(i,j) for i in 1:p for j in 1:rfSize] #Initialisation de window
    y_fix = [] #Ensemble de variables fixées
    y_mip = y_window #Ensemble des variables binaires libres dans le modèle
    y_lp = [(i,j) for i in 1:p for j in rfSize+1:len_T] #Ensemble des variables relaxées daans le modèle
    rf_or_fo = "RF"
    iter = 0
    while true
        #println("YYYYYYYYYYYYYYYYYYEEEEEEEEEEEEEEEEEESSSSSSSSSSSSSSS")
        iter+=1
        #=
        println("\t\t-------------------Itération ", iter, "--------------------")
        println("y_window : ",length(y_window))
        println("y_fix : ", length(y_fix))
        println("y_lp : ", length(y_lp))
        
        println("z_window : ",length(z_window))
        println("z_fix : ", length(z_fix))
        println("z_lp : ", length(z_lp))
        =#

        result = solve_model(mdl, y_fix, y_mip, z_fix, z_mip, sy, sz, rf_or_fo)
        sy = result["sy"]
        sz = result["sz"]
        sc = result["sc"]
        mdl = result["model"]
        #display(sy)
        curseur += ceil(Int64, step)  #On déplace le curseur
        #println("curseur = ", curseur)
        if curseur + rfSize <= len_T #On vérifie si depuis curseur on peut avoir rfSize variables
            y_window = [(i,j) for i in 1:p for j in curseur:curseur+rfSize-1]
            z_window = [(k,t) for t in curseur:curseur+rfSize-1 for k in 1:t] 
        else  #Sinon on prend de curseur jusqu'à la fin
            y_window = [(i,j) for i in 1:p for j in curseur:len_T] 
            z_window = [(k,t) for t in curseur:len_T for k in 1:t]
        end
        
        #Mise en jour des ensembles 
        z_fix = vcat(z_fix, [elt for elt in z_mip if !(elt in z_window)])
        z_mip = z_window
        z_lp = [elt for elt in z_lp if !(elt in z_window)]
        
        y_fix = vcat(y_fix, [elt for elt in y_mip if !(elt in y_window)])
        y_mip = y_window
        y_lp = [elt for elt in y_lp if !(elt in y_window)]
        obj = result["obj"]
        sx = result["sx"]
        #println("Objectif : ", obj)

        if (all(isinteger, sy) && all(isinteger, sz))
            break
        end
    end
    timeElapsed = round(time() - begin_time, digits = 4)
    return Dict("obj" => obj, "sx" => sx, "sy" => sy, "sz" => sz, "sc" => sc, "time" => timeElapsed, "iterations" => iter)

end



function RelaxAndFix_row(mdl, rfSize, step, instance_dict)
    #=
        PARCOURS EN COLONNE PAR BLOC
        mdl = modèle crée 
        rfSize = Taille de la fenêtre de variable libres binaires 
        à chaque itération
        step = Nombre de nouvelle variables à ajouter
        Notons que overlap est également la proportion de nouvelles 
        variables ajoutées dans la fenêtre. Ainsi 1- overlap est la 
        proportion de variable par rapport à rf Size qui sont réoptimisées 
    =#
    begin_time = time()
    len_T = instance_dict["t"]
    T = instance_dict["T"] #Nombre de période 
    p = instance_dict["p"] #Nombrede produits 

    #Résolution du problème linéaire avec y continue
    set_silent(mdl)
    JuMP.optimize!(mdl)
    y = mdl[:y]
    z = mdl[:z]
    sy = JuMP.value.(y)
    sz = JuMP.value.(z)
    #display(sy)

    curseur = 1 #curseur est comme un pointeur sur l'évolution dans la matrice des variables
    #step = overlap*rfSize
    #println("step = ", step)

    #Initialisation de l'ensemble de toutes les cases de la matrices selon l'orientation choisi (windowType)
    
    #println(sol_window)
    #sol_window = order_variable(sol_window, instance_dict)
    #println(sol_window)
    z_window = [(k,t) for k in 1:rfSize for t in k:len_T]
    z_fix = []
    z_mip = z_window
    z_lp = [(k,t) for k in rfSize+1:len_T for t in k:len_T]

    y_window = [(i,j) for i in 1:rfSize for j in T] #Initialisation de window
    y_fix = [] #Ensemble de variables fixées
    y_mip = y_window #Ensemble des variables binaires libres dans le modèle
    y_lp = [(i,j) for i in rfSize+1:p for j in T] #Ensemble des variables relaxées daans le modèle
    rf_or_fo = "RF"
    iter = 0
    while true
        #println("YYYYYYYYYYYYYYYYYYEEEEEEEEEEEEEEEEEESSSSSSSSSSSSSSS")
        iter+=1
        #=
        println("\t\t-------------------Itération ", iter, "--------------------")
        println("y_window : ",length(y_window))
        println("y_fix : ", length(y_fix))
        println("y_lp : ", length(y_lp))
        
        println("z_window : ",length(z_window))
        println("z_fix : ", length(z_fix))
        println("z_lp : ", length(z_lp))
        =#

        result = solve_model(mdl, y_fix, y_mip, z_fix, z_mip, sy, sz, rf_or_fo)
        sy = result["sy"]
        sz = result["sz"]
        sc = result["sc"]
        mdl = result["model"]
        #display(sy)
        curseur += ceil(Int64, step)  #On déplace le curseur
        #println("curseur = ", curseur)
        if curseur + rfSize <= p #On vérifie si depuis curseur on peut avoir rfSize variables
            y_window = [(i,j) for i in curseur:curseur+rfSize-1 for j in T] 
            z_window = [(k,t) for k in curseur:curseur+rfSize-1 for t in k:len_T] 
        else  #Sinon on prend de curseur jusqu'à la fin
            y_window = [(i,j) for i in curseur:p for j in T]
            z_window = [(k,t) for k in curseur:len_T for t in k:len_T]
        end
        
        #Mise en jour des ensembles 
        z_fix = vcat(z_fix, [elt for elt in z_mip if !(elt in z_window)])
        z_mip = z_window
        z_lp = [elt for elt in z_lp if !(elt in z_window)]
        
        y_fix = vcat(y_fix, [elt for elt in y_mip if !(elt in y_window)])
        y_mip = y_window
        y_lp = [elt for elt in y_lp if !(elt in y_window)]
        obj = result["obj"]
        sx = result["sx"]
        #println("Objectif : ", obj)
        if all(isinteger, sy) && all(isinteger, sz)
            return Dict("obj" => obj, "sx" => sx, "sy" => sy, "sz" => sz, "sc" => sc)
        end
    end
end



function FixAndOptimize_column(mdl, sol_y, sol_z, foSize, step, instance_dict)
    begin_time = time()
    len_T = instance_dict["t"]
    T = instance_dict["T"]
    p = instance_dict["p"]
    #display(sol_y)
    sy = sol_y
    sz = sol_z
    sc = []
    sx, sI= [], []
    obj = 0
    
    #step = overlap*foSize
    #println("step = ", step)

    rf_or_fo = "FO"
    
    #println("windowType = ", windowType)
    sol_z_window = [(k,t) for t in T for k in 1:t]
    sol_y_window = [(i,j) for i in 1:p, j in T]
    curseur = 0
    y_window = [(i,j) for i in 1:p for j in 1:foSize]
    y_mip = y_window
    y_fix = [elt for elt in sol_y_window if !(elt in y_window)]

    z_window = [(k,t) for t in 1:foSize for k in 1:t]
    z_mip = z_window
    z_fix = [elt for elt in sol_z_window if !(elt in z_window)]
    iter = 0
    while true
        iter+=1
        #=
        println("\t-------------------Itération ", iter, "--------------------")
        
        println("\nz_window : ", z_window)
        println("\nz_fix : ", z_fix)
        println("\nz_mip : ", z_mip)

        println("\ny_window : ", y_window)
        println("\ny_fix : ", y_fix)
        println("\ny_mip : ", y_mip)
        =#
        result = solve_model(mdl, y_fix, y_mip, z_fix, z_mip, sy, sz,  rf_or_fo)
        sy = result["sy"]
        sz = result["sz"]
        sc = result["sc"]
        mdl = result["model"]
        #display(sy)
        
        curseur += floor(Int64, step)

        if curseur + foSize <= len_T
            z_window = [(k,t) for t in curseur+1:curseur + foSize for k in 1:t]
            y_window = [(i,j) for i in 1:p for j in curseur+1:curseur + foSize]
        else
            z_window = [(k,t) for t in curseur+1:len_T for k in 1:t]
            y_window = [(i,j) for i in 1:p for j in curseur+1:len_T]
            #curseur = len_T
        end

        z_mip = z_window
        z_fix = [elt for elt in sol_z_window if !(elt in z_window)]
        
        y_mip = y_window
        y_fix = [elt for elt in sol_y_window if !(elt in y_window)]
        
        obj = result["obj"]
        sx = result["sx"]
        #println("\tObjectif : ", obj)
        
        if curseur >= len_T
            break
        end 
    end
    timeElapsed = round(time() - begin_time, digits = 4)
    return Dict("obj" => obj, "sx" => sx, "sy" => sy, "sz" => sz, "sc" => sc, "time" => timeElapsed, "iterations" => iter)
end 



function FixAndOptimize_row(mdl, sol_y, sol_z, foSize, step, instance_dict)
    begin_time = time()
    len_T = instance_dict["t"]
    T = instance_dict["T"]
    p = instance_dict["p"]
    #display(sol_y)
    sy = sol_y
    sz = sol_z
    sc = []
    sx, sI = [], []
    obj = 0
    
    #step = overlap*foSize
    #println("step = ", step)

    rf_or_fo = "FO"
    
    #println("windowType = ", windowType)
    sol_z_window = [(k,t) for t in T for k in 1:t]
    sol_y_window = [(i,j) for i in 1:p, j in T]
    curseur = 1

    y_window = [(i,j) for i in 1:foSize for j in T] 
    y_mip = y_window
    y_fix = [elt for elt in sol_y_window if !(elt in y_window)]

    z_window = [(k,t) for k in 1:foSize for t in k:len_T]
    z_mip = z_window
    z_fix = [elt for elt in sol_z_window if !(elt in z_window)]
    iter = 0
    while true
        iter+=1
        #=
        println("\t-------------------Itération ", iter, "--------------------")
        println("y_window : ", length(y_window))
        println("y_fix : ", length(y_fix))
        println("y_mip : ", length(y_mip))
        
        println("\nz_window : ", z_window)
        println("\nz_fix : ", z_fix)
        println("\nz_mip : ", z_mip)
        =#
        result = solve_model(mdl, y_fix, y_mip, z_fix, z_mip, sy, sz,  rf_or_fo)
        sy = result["sy"]
        sz = result["sz"]
        sc = result["sc"]
        mdl = result["model"]
        #display(sy)
        
        curseur += floor(Int64, step)

        if curseur + foSize <= p
            z_window = [(k,t) for k in curseur:curseur + foSize for t in k:len_T]
            y_window = [(i,j) for i in curseur:curseur+foSize for j in T]
        else
            z_window = [(k,t) for k in curseur:len_T for t in k:len_T]
            y_window = [(i,j) for i in curseur:p for j in T]
            curseur = t
        end

        z_mip = z_window
        z_fix = [elt for elt in sol_z_window if !(elt in z_window)]
        
        y_mip = y_window
        y_fix = [elt for elt in sol_y_window if !(elt in y_window)]
        
        obj = result["obj"]
        sx = result["sx"]
        #println("\tObjectif : ", obj)

        if curseur == t
            break
        end 
    end

    return Dict("obj" => obj, "sx" => sx, "sy" => sy, "sz" => sz, "sc" => sc)
end 



