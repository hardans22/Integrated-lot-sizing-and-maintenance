using XLSX
using DataFrames


function get_milp_obj_values(file_path)
    # Lecture des données du fichier Excel
    sheet_data = XLSX.readtable(file_path, "Sheet1")  # Remplacez "Sheet1" par le nom de votre feuille si nécessaire
    df = DataFrame(sheet_data)

    # Extraction et organisation des données
    result = Dict{String, Vector{Float64}}()
    for row in eachrow(df)
        # Extraction du préfixe de l'instance (par exemple, "5_5" de "5_5_1")
        instance_prefix = join(split(row[:Instances], "_")[1:2], "_")
        zt_value = row[:ZtObjectif]

        # Ajout des valeurs dans la clé correspondante
        if haskey(result, instance_prefix)
            push!(result[instance_prefix], zt_value)
        else
            result[instance_prefix] = [zt_value]
        end
    end

    return result
end

