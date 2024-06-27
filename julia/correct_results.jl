using XLSX


list_model_type = ["INITIAL_Zt", "INITIAL_Zkt", "PLANT_Zt", "PLANT_Zkt"]
list_alpha = [0.7, 0.8, 0.9]
list_option = ["", "ABC"]


for option_instance in list_option
    for alpha in list_alpha
        if alpha == 0.7
            Outputs_fold = "./RESULTS CONFIG 2/RESULTS MILP/Outputs_alpha_0.7/"
        elseif alpha == 0.8
            Outputs_fold = "./RESULTS CONFIG 2/RESULTS MILP/Outputs_alpha_0.8/"
        elseif alpha == 0.9
            Outputs_fold = "./RESULTS CONFIG 2/RESULTS MILP/Outputs_alpha_0.9/"
        end 

        for model_type in list_model_type

            if option_instance == "ABC"
                if model_type == "INITIAL_Zt"
                    all_results_path = Outputs_fold*"all_instances_result_milp_Zt_ABC_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_milp_Zt_ABC_1_thread.xlsx"
                elseif model_type == "INITIAL_Zkt"
                    all_results_path = Outputs_fold*"all_instances_result_milp_Zkt_ABC_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_milp_Zkt_ABC_1_thread.xlsx"
                elseif model_type == "PLANT_Zt"
                    all_results_path = Outputs_fold*"all_instances_result_plant_Zt_ABC_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_plant_Zt_ABC_1_thread.xlsx"
                elseif model_type == "PLANT_Zkt"
                    all_results_path = Outputs_fold*"all_instances_result_plant_Zkt_ABC_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_plant_Zkt_ABC_1_thread.xlsx"
                end
            else
                if model_type == "INITIAL_Zt"
                    all_results_path = Outputs_fold*"all_instances_result_milp_Zt_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_milp_Zt_1_thread.xlsx"
                elseif model_type == "INITIAL_Zkt"
                    all_results_path = Outputs_fold*"all_instances_result_milp_Zkt_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_milp_Zkt_1_thread.xlsx"
                elseif model_type == "PLANT_Zt"
                    all_results_path = Outputs_fold*"all_instances_result_plant_Zt_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_plant_Zt_1_thread.xlsx"
                elseif model_type == "PLANT_Zkt"
                    all_results_path = Outputs_fold*"all_instances_result_plant_Zkt_1_thread.xlsx"
                    agg_results_path = Outputs_fold*"result_plant_Zkt_1_thread.xlsx"
                end
            end 


            gap_list = XLSX.openxlsx(all_results_path) do xf
                sheet = xf[1]  # Accède à la première feuille (ou utilise le nom de la feuille)
                column = sheet[:, 4]
                return column
            end
            all_opt_list = []

            for x in gap_list[2:end]
                if x <= 0.01
                    push!(all_opt_list, 1)
                else
                    push!(all_opt_list, 0)
                end 
            end 

            XLSX.openxlsx(all_results_path, mode = "rw") do xf
                sheet = xf[1]  # Accède à la première feuille (ou utilise le nom de la feuille)
                # Ajouter le nom de la nouvelle colonne
                sheet[1, 7] = "Opt"

                # Ajouter les données de la nouvelle colonne
                for (i, data) in enumerate(all_opt_list)
                    sheet[i + 1, 7] = data
                end
            end
            
            size = 10
            agg_opt_list = []

            for i in 1:12
                temp = sum(all_opt_list[(i-1)*size + 1 : i*size])
                push!(agg_opt_list, temp)
            end

            XLSX.openxlsx(agg_results_path, mode = "rw") do xf
                sheet = xf[1]  # Accède à la première feuille (ou utilise le nom de la feuille)
                # Ajouter le nom de la nouvelle colonne
                sheet[1, 11] = "Opt"

                # Ajouter les données de la nouvelle colonne
                for (i, data) in enumerate(agg_opt_list)
                    sheet[i + 1, 11] = data
                end
            end
        end 
    end 
end 