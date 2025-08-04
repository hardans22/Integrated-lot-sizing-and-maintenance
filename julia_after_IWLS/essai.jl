using Pkg
Pkg.add("JSON")

using JSON

# Créer plusieurs dictionnaires avec des commentaires
dict1 = Dict("nom" => "Alice", "âge" => 30, "ville" => "Paris", "comment" => "Premier utilisateur")
dict2 = Dict("nom" => "Bob", "âge" => 25, "ville" => "Lyon", "comment" => "Deuxième utilisateur")
dict3 = Dict("nom" => "Charlie", "âge" => 35, "ville" => "Marseille", "comment" => "Troisième utilisateur")

# Les mettre dans une liste (array) de dictionnaires
dicts = [dict1, dict2, dict3]

# Convertir en JSON
json_string = JSON.json(dicts)

# Sauvegarder dans un fichier
open("dictionnaires_avec_commentaires.json", "w") do file
    write(file, json_string)
end
