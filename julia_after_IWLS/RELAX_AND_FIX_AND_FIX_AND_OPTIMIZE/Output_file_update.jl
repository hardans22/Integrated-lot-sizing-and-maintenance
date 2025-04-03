using XLSX, DataFrames, Statistics

folders_list = ["RFFO_dirac_degrad", "RFFO_dirac_degrad_with_Y", "RFFO_expo_degrad", "RFFO_expo_degrad_with_Y", "RFFO_linear_degrad", "RFFO_linear_degrad_with_Y"]


function remove_file(file_path)
    if isfile(file_path)
        rm(file_path)
        println("Fichier supprimé avec succès.")
    else
        println("Le fichier n'existe pas.")
    end
end

for first_fold in ["./RFFO_linear_degrad/", "./RFFO_linear_degrad_with_Y/"]
    milp_fold = "MILP_RESULTS/" 
    for second_fold in ["MTN-COST-CONFIG-1/", "MTN-COST-CONFIG-2/", "MTN-COST-CONFIG-3/"]
        for third_fold in ["Outputs_beta_0.05/", "Outputs_beta_0.10/", "Outputs_beta_0.15/"]
            milp_fp_Zt = first_fold*milp_fold*second_fold*third_fold*"all_instances_result_plant_Zt_1_thread.xlsx"
            milp_fp_Zkt = first_fold*milp_fold*second_fold*third_fold*"all_instances_result_plant_Zkt_1_thread.xlsx"
            
            all_rffo_fp_Zt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt.xlsx"
            all_rffo_fp_Zkt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt.xlsx"

            rffo_fp_Zt = first_fold*second_fold*third_fold*"result_RFFO_plant_Zt.xlsx"
            rffo_fp_Zkt = first_fold*second_fold*third_fold*"result_RFFO_plant_Zkt.xlsx"

            milp_data_Zt = DataFrame(XLSX.readtable(milp_fp_Zt, "Sheet1"))
            milp_data_Zkt = DataFrame(XLSX.readtable(milp_fp_Zkt, "Sheet1"))

            all_rffo_data_Zt = DataFrame(XLSX.readtable(all_rffo_fp_Zt, "Sheet1"))
            all_rffo_data_Zkt = DataFrame(XLSX.readtable(all_rffo_fp_Zkt, "Sheet1"))

            rffo_data_Zt = DataFrame(XLSX.readtable(rffo_fp_Zt, "Sheet1"))
            rffo_data_Zkt = DataFrame(XLSX.readtable(rffo_fp_Zkt, "Sheet1"))


            for i in 1:120
                if milp_data_Zt.Opt[i] == 1
                    all_rffo_data_Zt.rfGap[i] = missing
                    all_rffo_data_Zt.foGap[i] = missing
                end
                if milp_data_Zkt.Opt[i] == 1
                    all_rffo_data_Zkt.rfGap[i] = missing
                    all_rffo_data_Zkt.foGap[i] = missing
                end
            end

            temp_rfGap_Zt = []
            temp_foGap_Zt = []
            temp_rfGap_Zkt = []
            temp_foGap_Zkt = []
            for i in 0:10:110
                if all(ismissing, all_rffo_data_Zt.rfGap[i+1:i+10])
                    push!(temp_rfGap_Zt, missing)
                else
                    push!(temp_rfGap_Zt, round(mean(skipmissing(all_rffo_data_Zt.rfGap[i+1:i+10])), digits = 2))
                end

                if all(ismissing, all_rffo_data_Zt.foGap[i+1:i+10])
                    push!(temp_foGap_Zt, missing)
                else
                    push!(temp_foGap_Zt, round(mean(skipmissing(all_rffo_data_Zt.foGap[i+1:i+10])), digits = 2))
                end

                if all(ismissing, all_rffo_data_Zkt.rfGap[i+1:i+10])
                    push!(temp_rfGap_Zkt, missing)
                else
                    push!(temp_rfGap_Zkt, round(mean(skipmissing(all_rffo_data_Zkt.rfGap[i+1:i+10])), digits = 2))
                end

                if all(ismissing, all_rffo_data_Zkt.foGap[i+1:i+10])
                    push!(temp_foGap_Zkt, missing)
                else
                    push!(temp_foGap_Zkt, round(mean(skipmissing(all_rffo_data_Zkt.foGap[i+1:i+10])), digits = 2))
                end
            end
            rffo_data_Zt.rfGap = temp_rfGap_Zt
            rffo_data_Zt.foGap = temp_foGap_Zt

            rffo_data_Zkt.rfGap = temp_rfGap_Zkt
            rffo_data_Zkt.foGap = temp_foGap_Zkt

            new_all_rffo_fp_Zt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zt_new.xlsx"
            new_all_rffo_fp_Zkt = first_fold*second_fold*third_fold*"all_instances_result_RFFO_plant_Zkt_new.xlsx"
            new_rffo_fp_Zt = first_fold*second_fold*third_fold*"result_RFFO_plant_Zt_new.xlsx"
            new_rffo_fp_Zkt = first_fold*second_fold*third_fold*"result_RFFO_plant_Zkt_new.xlsx"
            
            remove_file(new_all_rffo_fp_Zt)
            remove_file(new_all_rffo_fp_Zkt)
            remove_file(new_rffo_fp_Zt)
            remove_file(new_rffo_fp_Zkt)
            
            XLSX.writetable(new_all_rffo_fp_Zt, "Sheet1" => Tables.columns(all_rffo_data_Zt))
            XLSX.writetable(new_all_rffo_fp_Zkt, "Sheet1" => Tables.columns(all_rffo_data_Zkt))
            XLSX.writetable(new_rffo_fp_Zt, "Sheet1" => Tables.columns(rffo_data_Zt))
            XLSX.writetable(new_rffo_fp_Zkt, "Sheet1" => Tables.columns(rffo_data_Zkt))
            println("Nouveaux fichiers Excel créé")
        end
    end
end