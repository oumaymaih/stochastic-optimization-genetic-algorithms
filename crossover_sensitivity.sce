// Exécuter depuis parameter_sensitivity.sce (matrice et taux requis).
// Problème 1 : Maximisation d'une fonction mathématique //

// Visualisation 2D de l'influence de pc //

// ------------------------------------------------------------------ //

figure(); clf();

// Moyenne de la fitness pour chaque pc (moyenne sur pm)
mean_pc = mean(mean_matrix, "c");

plot(crossover_rates, mean_pc, ...
     "-o", ...                  
     "LineWidth", 2.5, ...      
     "MarkerSize", 8, ...
     "MarkerFaceColor", color("blue"));

title("Influence du taux de croisement (pc) sur la fitness", "fontsize", 4);
xlabel("Taux de croisement (pc)", "fontsize", 3.5);
ylabel("Fitness moyenne", "fontsize", 3.5);

xgrid();
