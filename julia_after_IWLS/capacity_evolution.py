import matplotlib.pyplot as plt
import numpy as np

# Données
time_periods = [1, 2, 3, 4, 5]
C_max = 70
alpha = 0.8
available_capacity = [C_max, alpha * C_max, alpha**2 * C_max, C_max, alpha * C_max]

# Création du graphique
plt.figure(figsize=(10, 5))
plt.plot(time_periods, available_capacity, marker='o')

# Annotation des points
for i, (x, y) in enumerate(zip(time_periods, available_capacity)):
    if i == 0 or i == 3:
        plt.text(x, y + 2, r"$C_{\max}$", fontsize=10, ha='center')
    elif i == 1 or i == 4:
        plt.text(x, y - 2, r"$\alpha C_{\max}$", fontsize=10, ha='center')
    elif i == 2:
        plt.text(x, y - 2, r"$\alpha^2 C_{\max}$", fontsize=10, ha='center')

# Ajout des labels et du titre
plt.xlabel("Time periods")
plt.ylabel("Available capacity")
plt.title("Available capacity evolution")

# Ajout de la légende
plt.legend(["$z_1 = z_4 = 1$\n$z_2 = z_3 = z_5 = 0$"], loc="upper left", fontsize=10)

# Réglage des limites de l'axe y
plt.ylim(40, 80)
#plt.xlim(0, 5)


# Affichage
plt.grid(True, linestyle='--', alpha=0.8)
plt.show()
