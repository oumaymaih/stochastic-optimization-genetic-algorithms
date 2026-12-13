// Problème 1 : Maximisation d'une fonction mathématique //

// Analyse Paramétrique + Visualisation 3D  //

// ------------------------------------------------------------------ //

exec(get_absolute_file_path("parameter_sensitivity.sce") + "ga_core.sci", -1);

// === Paramètres ===
bounds = [-1, 2];
pop_size = 50;
generations = 200;
method = "roulette";  
num_blocks = 30;

crossover_rates = [0.6, 0.7, 0.8, 0.9];
mutation_rates  = [0.01, 0.05, 0.1, 0.2];

PC = crossover_rates;
PM = mutation_rates;

n_pc = length(PC);
n_pm = length(PM);

// -----------------------------------------------------------
// STOCKAGE DES RÉSULTATS POUR CHAQUE BLOC (pop initiale)
// -----------------------------------------------------------
results_blocks = zeros(num_blocks, n_pc, n_pm);

// -----------------------------------------------------------
// BOUCLE DESIGN EN BLOCS : même population pour les 16 comb.
// -----------------------------------------------------------
for b = 1:num_blocks

    for i = 1:n_pc
        for j = 1:n_pm
            // Même point de départ aléatoire pour chaque configuration du bloc.
            rand("uniform");
            rand("seed", b);

            [bx, bf] = genetic_algorithm(objective_function, bounds, ...
                       pop_size, generations, PC(i), PM(j), method);

            results_blocks(b, i, j) = bf;
        end
    end
end

// -----------------------------------------------------------
// CALCUL DES STATISTIQUES : MOYENNE, ÉCART-TYPE, SUCCÈS
// -----------------------------------------------------------
mean_matrix = zeros(n_pc, n_pm);
std_matrix  = zeros(n_pc, n_pm);
success_matrix = zeros(n_pc, n_pm);

for i = 1:n_pc
    for j = 1:n_pm

        values = results_blocks(:, i, j);

        mean_matrix(i,j) = mean(values);
        std_matrix(i,j)  = stdev(values);
        success_matrix(i,j) = sum(values >= 2.80) / num_blocks;

    end
end

disp("=== MATRICE DES MOYENNES ===");
disp(mean_matrix);

// ===============================================================
//                       VISUALISATION 3D
// ===============================================================

// vecteurs pc et pm
pc = crossover_rates;
pm = mutation_rates;

// grille fine
n_fine = 40;
pm_fine = linspace(min(pm), max(pm), n_fine);
pc_fine = linspace(min(pc), max(pc), n_fine);

// -----------------------------------------------------------
// INTERPOLATION 2D 
// -----------------------------------------------------------
n_pc = length(pc);
n_pm = length(pm);

temp = zeros(n_pc, n_fine);

// interpolation en pm
for i = 1:n_pc
    temp(i, :) = interp1(pm, mean_matrix(i, :), pm_fine, "spline");
end

// interpolation en pc
Z_fine = zeros(length(pc_fine), length(pm_fine));
for j = 1:length(pm_fine)
    col_vals = temp(:, j);
    Z_fine(:, j) = interp1(pc, col_vals, pc_fine, "spline");
end


// -----------------------------------------------------------
// Visualisation 3D
// -----------------------------------------------------------
figure();
clf();
plot3d(pm_fine, pc_fine, Z_fine', flag=[2 4 3]);
gca().auto_clear = "off";
colorbar();
title("Visualisation 3D");
xlabel("Taux de mutation (pm)");
ylabel("Taux de croisement (pc)");
zlabel("Fitness");

// Points originaux
x_points = [];
y_points = [];
z_points = [];

for ii = 1:n_pc
    for jj = 1:n_pm
        x_points = [x_points, pm(jj)];
        y_points = [y_points, pc(ii)];
        z_points = [z_points, mean_matrix(ii,jj)];
    end
end

scatter3d(x_points, y_points, z_points, 60, z_points);


// Les visualisations 2D utilisent les matrices calculées ci-dessus.
exec(get_absolute_file_path("parameter_sensitivity.sce") + "crossover_sensitivity.sce", -1);
exec(get_absolute_file_path("parameter_sensitivity.sce") + "mutation_sensitivity.sce", -1);
