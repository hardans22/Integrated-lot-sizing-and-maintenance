import matplotlib.pyplot as plt

# Données
time_periods = list(range(1, 11))  # 10 périodes
C_max = 100
alpha = 0.7
beta = 0.15
# Capacité disponible

available_capacity = [
    C_max, (C_max-beta*C_max), (C_max-2*beta*C_max), (C_max-3*beta*C_max),
    (C_max-4*beta*C_max), C_max, (C_max-beta*C_max), (C_max-2*beta*C_max),
    C_max, (C_max-beta*C_max)]
"""
available_capacity = [
    C_max, alpha * C_max, (alpha**2) * C_max, (alpha**3) * C_max, 
    (alpha**4) * C_max, C_max, alpha * C_max, (alpha**2) * C_max, 
    C_max, alpha * C_max
]
"""
# Création du graphique
plt.figure(figsize=(10, 6))
plt.plot(time_periods, available_capacity, marker='o')

# Annotation des points
"""
for i, (x, y) in enumerate(zip(time_periods, available_capacity)):
    if i == 0 or i == 5 or i == 8:
        plt.text(x, y + 2, r"$C_{\max}$", fontsize=10, ha='center')
    elif i == 1 or i == 6 or i == 9:
        plt.text(x, y - 4, r"$\alpha C_{\max}$", fontsize=10, ha='center')
    elif i == 2 or i == 7:
        plt.text(x, y - 4, r"$\alpha^2 C_{\max}$", fontsize=10, ha='center')
    elif i == 3:
        plt.text(x, y - 4, r"$\alpha^3 C_{\max}$", fontsize=10, ha='center')
    elif i == 4:
        plt.text(x, y - 4, r"$\alpha^4 C_{\max}$", fontsize=10, ha='center')
"""

for i, (x, y) in enumerate(zip(time_periods, available_capacity)):
    if i == 0 or i == 5 or i == 8:
        plt.text(x, y + 2, r"$C_{\max}$", fontsize=10, ha='center')
    elif i == 1 or i == 6 or i == 9:
        plt.text(x, y - 5, r"$C_{\max} - \beta C_{\max}$", fontsize=10, ha='center')
    elif i == 2 or i == 7:
        plt.text(x, y - 5, r"$C_{\max} - 2\beta C_{\max}$", fontsize=10, ha='center')
    elif i == 3:
        plt.text(x, y - 5, r"$C_{\max} - 3\beta C_{\max}$", fontsize=10, ha='center')
    elif i == 4:
        plt.text(x, y - 5, r"$C_{\max} - 4\beta C_{\max}$", fontsize=10, ha='center')


# Ajout des labels et du titre
plt.xlabel("Time periods")
plt.ylabel("Available capacity")
plt.title("Available capacity evolution over 10 periods")

# Ajout de la légende
#plt.legend(["$z_1, z_6, z_9 = 1$\n$z_2, z_3, z_4, z_5, z_7, z_8, z_{10} = 0$"], loc="upper left", fontsize=10)

textstr = "$z_1, z_6, z_9 = 1$\n$z_2, z_3, z_4, z_5, z_7, z_8, z_{10} = 0$"
props = dict(boxstyle='round', facecolor='white', edgecolor='black')
plt.text(0.02, 0.98, textstr, transform=plt.gca().transAxes, fontsize=10,
         verticalalignment='top', horizontalalignment='left', bbox=props)

# Réglage des limites de l'axe y
plt.ylim(30, 120)
plt.xticks([i for i in range(1,11)])
# Affichage
plt.grid(True, linestyle='--')
plt.show()
