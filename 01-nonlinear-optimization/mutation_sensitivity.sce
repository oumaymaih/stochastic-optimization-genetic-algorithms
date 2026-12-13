// Exécuter depuis parameter_sensitivity.sce (matrice et taux requis).
// Problème 1 : Maximisation d'une fonction mathématique //

// Visualisation 2D de l'influence de pm //

// ------------------------------------------------------------------ //
figure(); clf();

mean_pm = mean(mean_matrix, "r");

plot(mutation_rates, mean_pm, ...
     "-s", ...                 
     "LineWidth", 2.5, ...
     "MarkerSize", 8, ...
     "MarkerFaceColor", color("red"));

title("Influence du taux de mutation (pm) sur la fitness", "fontsize", 4);
xlabel("Taux de mutation (pm)", "fontsize", 3.5);
ylabel("Fitness moyenne", "fontsize", 3.5);

xgrid();
