using JuMP, Random, PyCall, Profile, Plots

include("./genetic_algorithm.jl")

pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")

option_instance = ""
alpha = 0.7
ChangeOutputFiles = false
cost_config = "config2"

p = 100
t = 25
println("p = ", p)
println("t = ", t)

version = 1
println("\nEssai pour compilation\n")
if option_instance == "ABC"
	file_p = "../instances/instances_config_1_ABC/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
else
	file_p = "../instances/instances_config_1/rd_instance_" * string(p) * "_" * string(t) * "_" * string(version) *".txt";
end    
instance = init.gen_instance(p,t, fp=file_p); 
instance["P"] = 1:p;
instance["T"] = 1:t;
instance["t"] = t
instance["p"] = p 
@time result2 =  genetic_algorithm(instance, 20, 20, 0.1)
  

for version in 1:1
	println("\n------------------------------INSTANCE ", version, "----------------------------\n")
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
	cmax = instance_dict["cmax"]
	mtn_cost = instance_dict["mtn_cost"]
	if cost_config == "config2"
		temp = instance_dict["mtn_cost"]
		instance_dict["mtn_cost"] = [temp[l]*p for l in 1:t]
	end
	set_up_cost = instance_dict["set_up_cost"]





	println("ALGORITHME GÉNÉTIQUE")

	len_pop = 20
	nbr_iteration = 2000
	mut_prob = 0.1
	println("len_pop = ", len_pop)
	println("Nbr_iteration = ", nbr_iteration)
	for i in 1:1
		println("---------RUN ", i, "----------")
		@time result =  genetic_algorithm(instance_dict, len_pop,nbr_iteration, mut_prob)   

		objectives = result["objectives"]
		best_sol = result["best_sol"]
		
		println("best_sol = ", best_sol.obj)
		println("Nombre de maintenance = ",sum(best_sol.z))
		sz = best_sol.z
		sc = best_sol.c
		sy = best_sol.y
		su = best_sol.u
		println("Feasibility of solution : ", verify_solution(best_sol.x, best_sol.I, sy, sz, sc, instance_dict))
		println("Maintenance : ",sz)
		println("Surplus : ",su) 
		#println("Matrice des setup : ")
		#display(sy)
		l = []
		for i in 1:p
			push!(l, sum(sy[i,:]))
		end
		println(l)
		objectives = result["objectives"]
		len = length(objectives)
		#=
		gr()
		plt = plot(1:len, objectives, label = "", xlabelfontsize=8, ylabelfontsize=8, title="Evolution de la fonction objectif ", titlefontsize=10, lw=1, size=(700, 400))
		xlabel!("Nombre d'itération")
		ylabel!("Valeur de la fonction objectif")
		#savefig("img35-25-1.png")
		display(plt)  # Affiche le graphique
		=#
	end
end