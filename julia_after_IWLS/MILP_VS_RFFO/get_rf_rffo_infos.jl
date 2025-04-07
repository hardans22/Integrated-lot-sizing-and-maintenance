using XLSX
using DataFrames


function get_rf_rffo_time(file_path,rf_or_rffo)
    # Lecture des données du fichier Excel
    sheet_data = XLSX.readtable(file_path, "Sheet1")  # Remplacez "Sheet1" par le nom de votre feuille si nécessaire
    df = DataFrame(sheet_data)

    # Extraction et organisation des données
    result = Dict{String, Vector{Float64}}()
    for row in eachrow(df)
        # Extraction du préfixe de l'instance (par exemple, "5_5" de "5_5_1")
        instance_prefix = join(split(row[:Instances], "_")[1:2], "_")
        if rf_or_rffo == "RF"
            zt_time = row[:rfTime]
        elseif rf_or_rffo == "RFFO"
            zt_time = row[:RFFOTime]
        end 

        # Ajout des valeurs dans la clé correspondante
        if haskey(result, instance_prefix)
            push!(result[instance_prefix], zt_time)
        else
            result[instance_prefix] = [zt_time]
        end
    end

    return result
end

function get_rf_rffo_obj(file_path,rf_or_rffo)
    # Lecture des données du fichier Excel
    sheet_data = XLSX.readtable(file_path, "Sheet1")  # Remplacez "Sheet1" par le nom de votre feuille si nécessaire
    df = DataFrame(sheet_data)

    # Extraction et organisation des données
    result = Dict{String, Vector{Float64}}()
    for row in eachrow(df)
        # Extraction du préfixe de l'instance (par exemple, "5_5" de "5_5_1")
        instance_prefix = join(split(row[:Instances], "_")[1:2], "_")
        if rf_or_rffo == "RF"
            zt_time = row[:rfObjectif]
        elseif rf_or_rffo == "RFFO"
            zt_time = row[:foObjectif]
        end 

        # Ajout des valeurs dans la clé correspondante
        if haskey(result, instance_prefix)
            push!(result[instance_prefix], zt_time)
        else
            result[instance_prefix] = [zt_time]
        end
    end

    return result
end

