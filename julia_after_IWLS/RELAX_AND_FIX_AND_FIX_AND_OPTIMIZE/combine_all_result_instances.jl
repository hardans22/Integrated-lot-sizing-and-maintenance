using XLSX, DataFrames

function remove_file(file_path)
    if isfile(file_path)
        rm(file_path)
        println("Fichier supprimé avec succès.")
    else
        println("Le fichier n'existe pas.")
    end
end

type_mtn_list, value_mtn_list, gamma_list, type_cost_list, model_list = [], [], [], [], []
items_list, periods_list, Y_list, rfObj_list, rfGap_list = [], [], [], [], []
rfTime_list, foObj_list, foGap_list, foTime_list, RFFOTime_list = [], [], [], [], []
nbr_opt_list =  []

append!(type_mtn_list, fill("dirac", 12960))
append!(type_mtn_list, fill("expo", 4320))
append!(type_mtn_list, fill("linear", 4320))
append!(type_cost_list, vcat(fill("config1", 2160), fill("config2", 2160), fill("config3", 2160)))
append!(type_cost_list, vcat(fill("config1", 2160), fill("config2", 2160), fill("config3", 2160)))
append!(type_cost_list, vcat(fill("config1", 720), fill("config2", 720), fill("config3", 720)))
append!(type_cost_list, vcat(fill("config1", 720), fill("config2", 720), fill("config3", 720)))
append!(type_cost_list, vcat(fill("config1", 720), fill("config2", 720), fill("config3", 720)))
append!(type_cost_list, vcat(fill("config1", 720), fill("config2", 720), fill("config3", 720)))
append!(Y_list, vcat(fill("no", 6480)))
append!(Y_list, vcat(fill("yes", 6480)))
append!(Y_list, vcat(fill("no", 2160)))
append!(Y_list, vcat(fill("yes", 2160)))
append!(Y_list, vcat(fill("no", 2160)))
append!(Y_list, vcat(fill("yes", 2160)))


for first_fold in ["./RFFO_dirac_degrad/", "./RFFO_dirac_degrad_with_Y/", "./RFFO_expo_degrad/", "./RFFO_expo_degrad_with_Y/", "./RFFO_linear_degrad/", "./RFFO_linear_degrad_with_Y/"]
    for second_fold in ["MTN-COST-CONFIG-1/", "MTN-COST-CONFIG-2/", "MTN-COST-CONFIG-3/"]
        if first_fold == "./RFFO_dirac_degrad/"
            append!(gamma_list, vcat(fill(2, 720), fill(3, 720), fill(5, 720)))
            for third_fold in ["Outputs_gamma_2/", "Outputs_gamma_3/", "Outputs_gamma_5/"]
                append!(value_mtn_list, vcat(fill(0.1, 240), fill(0.3, 240), fill(0.5, 240)))
                for fourth_fold in ["Outputs_delta_0.1/", "Outputs_delta_0.3/", "Outputs_delta_0.5/"]
                    append!(model_list, [fill("classical", 120); fill("transport", 120)])
                    append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                    append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])

                    for i in 1:8  
                        append!(periods_list, [fill(5, 10); fill(10, 10); fill(25, 10)])
                    end

                    rffo_fp_Zt = first_fold*second_fold*third_fold*fourth_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
                    rffo_fp_Zkt = first_fold*second_fold*third_fold*fourth_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
                    rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
                    rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))

                    append!(rfObj_list, rffo_data_Zt.rfObjectif)
                    append!(rfObj_list, rffo_data_Zkt.rfObjectif)
                    append!(rfGap_list, rffo_data_Zt.rfGap)
                    append!(rfGap_list, rffo_data_Zkt.rfGap)
                    append!(rfTime_list, rffo_data_Zt.rfTime)
                    append!(rfTime_list, rffo_data_Zkt.rfTime)
                    append!(foObj_list, rffo_data_Zt.foObjectif)
                    append!(foObj_list, rffo_data_Zkt.foObjectif)
                    append!(foGap_list, rffo_data_Zt.foGap)
                    append!(foGap_list, rffo_data_Zkt.foGap)
                    append!(foTime_list, rffo_data_Zt.foTime)
                    append!(foTime_list, rffo_data_Zkt.foTime)
                    append!(RFFOTime_list, rffo_data_Zt.RFFOTime)
                    append!(RFFOTime_list, rffo_data_Zkt.RFFOTime)
                    append!(nbr_opt_list, rffo_data_Zt.OptOrNot)
                    append!(nbr_opt_list, rffo_data_Zkt.OptOrNot)

                end 
            end

        elseif first_fold == "./RFFO_dirac_degrad_with_Y/"
            append!(gamma_list, vcat(fill(2, 720), fill(3, 720), fill(5, 720)))
            for third_fold in ["Outputs_gamma_2/", "Outputs_gamma_3/", "Outputs_gamma_5/"]
                append!(value_mtn_list, vcat(fill(0.1, 240), fill(0.3, 240), fill(0.5, 240)))
                for fourth_fold in ["Outputs_delta_0.1/", "Outputs_delta_0.3/", "Outputs_delta_0.5/"]
                    append!(model_list, [fill("classical", 120); fill("transport", 120)])
                    append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                    append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])

                    for i in 1:8    
                        append!(periods_list, [fill(5, 10); fill(10, 10); fill(25, 10)])
                    end

                    rffo_fp_Zt = first_fold*second_fold*third_fold*fourth_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
                    rffo_fp_Zkt = first_fold*second_fold*third_fold*fourth_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
                    rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
                    rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))

                    append!(rfObj_list, rffo_data_Zt.rfObjectif)
                    append!(rfObj_list, rffo_data_Zkt.rfObjectif)
                    append!(rfGap_list, rffo_data_Zt.rfGap)
                    append!(rfGap_list, rffo_data_Zkt.rfGap)
                    append!(rfTime_list, rffo_data_Zt.rfTime)
                    append!(rfTime_list, rffo_data_Zkt.rfTime)
                    append!(foObj_list, rffo_data_Zt.foObjectif)
                    append!(foObj_list, rffo_data_Zkt.foObjectif)
                    append!(foGap_list, rffo_data_Zt.foGap)
                    append!(foGap_list, rffo_data_Zkt.foGap)
                    append!(foTime_list, rffo_data_Zt.foTime)
                    append!(foTime_list, rffo_data_Zkt.foTime)
                    append!(RFFOTime_list, rffo_data_Zt.RFFOTime)
                    append!(RFFOTime_list, rffo_data_Zkt.RFFOTime)
                    append!(nbr_opt_list, rffo_data_Zt.OptOrNot)
                    append!(nbr_opt_list, rffo_data_Zkt.OptOrNot)
                end 
            end
        
        elseif first_fold == "./RFFO_expo_degrad/"
            append!(gamma_list, fill(0, 720))
            append!(value_mtn_list, vcat(fill(0.7, 240), fill(0.8, 240), fill(0.9, 240)))
            for third_fold in ["Outputs_alpha_0.7/", "Outputs_alpha_0.8/", "Outputs_alpha_0.9/"]
                append!(model_list, [fill("classical", 120); fill("transport", 120)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])

                for i in 1:8    
                    append!(periods_list, [fill(5, 10); fill(10, 10); fill(25, 10)])
                end

                rffo_fp_Zt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
                rffo_fp_Zkt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
                rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
                rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))

                append!(rfObj_list, rffo_data_Zt.rfObjectif)
                append!(rfObj_list, rffo_data_Zkt.rfObjectif)
                append!(rfGap_list, rffo_data_Zt.rfGap)
                append!(rfGap_list, rffo_data_Zkt.rfGap)
                append!(rfTime_list, rffo_data_Zt.rfTime)
                append!(rfTime_list, rffo_data_Zkt.rfTime)
                append!(foObj_list, rffo_data_Zt.foObjectif)
                append!(foObj_list, rffo_data_Zkt.foObjectif)
                append!(foGap_list, rffo_data_Zt.foGap)
                append!(foGap_list, rffo_data_Zkt.foGap)
                append!(foTime_list, rffo_data_Zt.foTime)
                append!(foTime_list, rffo_data_Zkt.foTime)
                append!(RFFOTime_list, rffo_data_Zt.RFFOTime)
                append!(RFFOTime_list, rffo_data_Zkt.RFFOTime)
                append!(nbr_opt_list, rffo_data_Zt.OptOrNot)
                append!(nbr_opt_list, rffo_data_Zkt.OptOrNot)
            end

        elseif first_fold == "./RFFO_expo_degrad_with_Y/"
            append!(gamma_list, fill(0, 720))
            append!(value_mtn_list, vcat(fill(0.7, 240), fill(0.8, 240), fill(0.9, 240)))
            for third_fold in ["Outputs_alpha_0.7/", "Outputs_alpha_0.8/", "Outputs_alpha_0.9/"]
                append!(model_list, [fill("classical", 120); fill("transport", 120)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])

                for i in 1:8    
                    append!(periods_list, [fill(5, 10); fill(10, 10); fill(25, 10)])
                end

                rffo_fp_Zt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
                rffo_fp_Zkt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
                rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
                rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))

                append!(rfObj_list, rffo_data_Zt.rfObjectif)
                append!(rfObj_list, rffo_data_Zkt.rfObjectif)
                append!(rfGap_list, rffo_data_Zt.rfGap)
                append!(rfGap_list, rffo_data_Zkt.rfGap)
                append!(rfTime_list, rffo_data_Zt.rfTime)
                append!(rfTime_list, rffo_data_Zkt.rfTime)
                append!(foObj_list, rffo_data_Zt.foObjectif)
                append!(foObj_list, rffo_data_Zkt.foObjectif)
                append!(foGap_list, rffo_data_Zt.foGap)
                append!(foGap_list, rffo_data_Zkt.foGap)
                append!(foTime_list, rffo_data_Zt.foTime)
                append!(foTime_list, rffo_data_Zkt.foTime)
                append!(RFFOTime_list, rffo_data_Zt.RFFOTime)
                append!(RFFOTime_list, rffo_data_Zkt.RFFOTime)
                append!(nbr_opt_list, rffo_data_Zt.OptOrNot)
                append!(nbr_opt_list, rffo_data_Zkt.OptOrNot) 
            end
        
        elseif first_fold == "./RFFO_linear_degrad/"
            append!(gamma_list, fill(0, 720))
            append!(value_mtn_list, vcat(fill(0.05, 240), fill(0.10, 240), fill(0.15, 240)))
            for third_fold in ["Outputs_beta_0.05/", "Outputs_beta_0.10/", "Outputs_beta_0.15/"]
                append!(model_list, [fill("classical", 120); fill("transport", 120)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])

                for i in 1:8   
                    append!(periods_list, [fill(5, 10); fill(10, 10); fill(25, 10)])
                end

                rffo_fp_Zt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
                rffo_fp_Zkt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
                rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
                rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))

                append!(rfObj_list, rffo_data_Zt.rfObjectif)
                append!(rfObj_list, rffo_data_Zkt.rfObjectif)
                append!(rfGap_list, rffo_data_Zt.rfGap)
                append!(rfGap_list, rffo_data_Zkt.rfGap)
                append!(rfTime_list, rffo_data_Zt.rfTime)
                append!(rfTime_list, rffo_data_Zkt.rfTime)
                append!(foObj_list, rffo_data_Zt.foObjectif)
                append!(foObj_list, rffo_data_Zkt.foObjectif)
                append!(foGap_list, rffo_data_Zt.foGap)
                append!(foGap_list, rffo_data_Zkt.foGap)
                append!(foTime_list, rffo_data_Zt.foTime)
                append!(foTime_list, rffo_data_Zkt.foTime)
                append!(RFFOTime_list, rffo_data_Zt.RFFOTime)
                append!(RFFOTime_list, rffo_data_Zkt.RFFOTime)
                append!(nbr_opt_list, rffo_data_Zt.OptOrNot)
                append!(nbr_opt_list, rffo_data_Zkt.OptOrNot)   
            end

        elseif first_fold == "./RFFO_linear_degrad_with_Y/"
            append!(gamma_list, fill(0, 720))
            append!(value_mtn_list, vcat(fill(0.05, 240), fill(0.10, 240), fill(0.15, 240)))
            for third_fold in ["Outputs_beta_0.05/", "Outputs_beta_0.10/", "Outputs_beta_0.15/"]
                append!(model_list, [fill("classical", 120); fill("transport", 120)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                append!(items_list, [fill(5, 30); fill(20, 30); fill(50, 30); fill(100, 30)])
                
                for i in 1:8    
                    append!(periods_list, [fill(5, 10); fill(10, 10); fill(25, 10)])
                end

                rffo_fp_Zt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
                rffo_fp_Zkt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"
                rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
                rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))

                append!(rfObj_list, rffo_data_Zt.rfObjectif)
                append!(rfObj_list, rffo_data_Zkt.rfObjectif)
                append!(rfGap_list, rffo_data_Zt.rfGap)
                append!(rfGap_list, rffo_data_Zkt.rfGap)
                append!(rfTime_list, rffo_data_Zt.rfTime)
                append!(rfTime_list, rffo_data_Zkt.rfTime)
                append!(foObj_list, rffo_data_Zt.foObjectif)
                append!(foObj_list, rffo_data_Zkt.foObjectif)
                append!(foGap_list, rffo_data_Zt.foGap)
                append!(foGap_list, rffo_data_Zkt.foGap)
                append!(foTime_list, rffo_data_Zt.foTime)
                append!(foTime_list, rffo_data_Zkt.foTime)
                append!(RFFOTime_list, rffo_data_Zt.RFFOTime)
                append!(RFFOTime_list, rffo_data_Zkt.RFFOTime)
                append!(nbr_opt_list, rffo_data_Zt.OptOrNot)
                append!(nbr_opt_list, rffo_data_Zkt.OptOrNot)  
            end
            
        end

    end
end



dataframe = DataFrame(TypeMaintenance = type_mtn_list, ValueMaintenance = value_mtn_list, Gamma = gamma_list,
    TypeCost = type_cost_list, Model = model_list, Items = items_list, Periods = periods_list, Y = Y_list,
    RFObj = rfObj_list, rfGap = rfGap_list, RFTime = rfTime_list, FOObj = foObj_list, FOGap = foGap_list, 
    FOTime = foTime_list, RFFOTime = RFFOTime_list, Opt_or_Not = nbr_opt_list
)

# Supprimer le fichier existant
remove_file("all_instances_results_rffo.xlsx")

# Écrire les données réorganisées dans le fichier Excel
XLSX.writetable("all_instances_results_rffo.xlsx", dataframe)
println("Fichier créé")