using PyCall

include("./model.jl")

pushfirst!(PyVector(pyimport("sys")."path"), "../")
init  = pyimport("__init__")

option_instance = ""
nbr_thread = 1
pl = true
silent = true
alpha = 0.7
ChangeOutputFiles = false
cost_config = "config2"

p = 100
t = 10
println("p = ", p)
println("t = ", t)

for version in 1:10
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

    solution = model_mip_zt(instance_dict, nbr_thread, silent, pl)
    sz = solution["z"]
    #display(sz)
    temp = 0
    for t in 1:t
        if sz[t] >= 0.35
            temp += 1
        end
    end 
    println(temp)
end 