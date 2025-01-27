using XLSX, DataFrames

function combine_results(fichiers)
    # Créer une liste pour stocker toutes les lignes combinées
    new_df = DataFrame()

    # Boucle sur tous les fichiers
    for (index, fichier) in enumerate(fichiers)
        # Charger le fichier Excel
        println(fichier)
        XLSX.openxlsx(fichier) do xlsx
            # Lire la première feuille
            sheet_data = XLSX.readtable(fichier, "Sheet1") 
            df = DataFrame(sheet_data)
            #println(df)
                new_df = vcat(new_df, df)
        end
    end

    return new_df
end 

function nbr_opt_correction(file_path_1, file_path_2)
    all_opt = []
    XLSX.openxlsx(file_path_1, mode="rw") do xf
        # Lire les données de la feuille dans un DataFrame
        sheet = xf["Sheet1"]
        data = DataFrame(XLSX.readtable(file_path_1, "Sheet1"))
    
        # Vérifier si la colonne "Gap" est présente et ajouter "Opt" en fonction de la condition
        
        data.Opt = map(x -> x <= 0.01 ? 1 : 0, data.Gap)
        all_opt = data.Opt
        #println(all_opt)
        # Écrire les données mises à jour dans la même feuille
        XLSX.writetable!(sheet, Tables.columns(data), Tables.schema(data).names)
        println("Fichier mis à jour avec la colonne 'Opt'.")
    end

    XLSX.openxlsx(file_path_2, mode="rw") do xf
        # Lire les données de la feuille dans un DataFrame
        sheet = xf["Sheet1"]
        data = DataFrame(XLSX.readtable(file_path_2, "Sheet1"))
    
        # Vérifier si la colonne "Gap" est présente et ajouter "Opt" en fonction de la condition
        temp = []
        for i in 0:10:20
            push!(temp, sum(all_opt[j] for j in i+1:i+10))
        end
        data.Opt = temp
        # Écrire les données mises à jour dans la même feuille
        XLSX.writetable!(sheet, Tables.columns(data), Tables.schema(data).names)
        println("Fichier mis à jour avec la colonne 'Opt'.")
    end
end

function remove_file(file_path)
    if isfile(file_path)
        rm(file_path)
        println("Fichier supprimé avec succès.")
    else
        println("Le fichier n'existe pas.")
    end
end

for first_fold in ["./Y_variable_is_binary/MTN-COST-CONFIG-1/", "./Y_variable_is_binary/MTN-COST-CONFIG-2/", "./Y_variable_is_binary/MTN-COST-CONFIG-3/"]
    for second_fold in ["Outputs_gamma_2/", "Outputs_gamma_3/", "Outputs_gamma_5/"]
        for third_fold in ["Outputs_delta_0.1/", "Outputs_delta_0.3/", "Outputs_delta_0.5/"]
            
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_5/all_instances_result_plant_Zkt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_5/result_plant_Zkt_1_thread.xlsx")
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_5/all_instances_result_plant_Zt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_5/result_plant_Zt_1_thread.xlsx")
            
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_20/all_instances_result_plant_Zkt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_20/result_plant_Zkt_1_thread.xlsx")
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_20/all_instances_result_plant_Zt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_20/result_plant_Zt_1_thread.xlsx")
            
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_50/all_instances_result_plant_Zkt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_50/result_plant_Zkt_1_thread.xlsx")
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_50/all_instances_result_plant_Zt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_50/result_plant_Zt_1_thread.xlsx")
            
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_100/all_instances_result_plant_Zkt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_100/result_plant_Zkt_1_thread.xlsx")
            nbr_opt_correction(first_fold*second_fold*third_fold*"Items_100/all_instances_result_plant_Zt_1_thread.xlsx", first_fold*second_fold*third_fold*"Items_100/result_plant_Zt_1_thread.xlsx")
            
            list_fichiers_1 = [
                first_fold*second_fold*third_fold*"Items_5/all_instances_result_plant_Zkt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_20/all_instances_result_plant_Zkt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_50/all_instances_result_plant_Zkt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_100/all_instances_result_plant_Zkt_1_thread.xlsx"
            
            ]
        
            list_fichiers_2 = [
                first_fold*second_fold*third_fold*"Items_5/all_instances_result_plant_Zt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_20/all_instances_result_plant_Zt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_50/all_instances_result_plant_Zt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_100/all_instances_result_plant_Zt_1_thread.xlsx"
            ]
        
            list_fichiers_3 = [
                first_fold*second_fold*third_fold*"Items_5/result_plant_Zkt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_20/result_plant_Zkt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_50/result_plant_Zkt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_100/result_plant_Zkt_1_thread.xlsx",
            ]
            
            list_fichiers_4 = [
                first_fold*second_fold*third_fold*"Items_5/result_plant_Zt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_20/result_plant_Zt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_50/result_plant_Zt_1_thread.xlsx",
                first_fold*second_fold*third_fold*"Items_100/result_plant_Zt_1_thread.xlsx"
            ]

            Output_df_1 = combine_results(list_fichiers_1)
            Output_df_2 = combine_results(list_fichiers_2)
            Output_df_3 = combine_results(list_fichiers_3)
            Output_df_4 = combine_results(list_fichiers_4)
            
            remove_file(first_fold*second_fold*third_fold*"all_instances_result_plant_Zkt_1_thread.xlsx")
            remove_file(first_fold*second_fold*third_fold*"all_instances_result_plant_Zt_1_thread.xlsx")
            remove_file(first_fold*second_fold*third_fold*"result_plant_Zkt_1_thread.xlsx")
            remove_file(first_fold*second_fold*third_fold*"result_plant_Zt_1_thread.xlsx")

            XLSX.writetable(first_fold*second_fold*third_fold*"all_instances_result_plant_Zkt_1_thread.xlsx", Output_df_1)
            XLSX.writetable(first_fold*second_fold*third_fold*"all_instances_result_plant_Zt_1_thread.xlsx", Output_df_2)
            XLSX.writetable(first_fold*second_fold*third_fold*"result_plant_Zkt_1_thread.xlsx", Output_df_3)
            XLSX.writetable(first_fold*second_fold*third_fold*"result_plant_Zt_1_thread.xlsx", Output_df_4)


        end
    end
end





