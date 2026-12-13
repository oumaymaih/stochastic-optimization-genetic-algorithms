// Problème 1 : Maximisation d'une fonction mathématique //

// Analyse des méthodes de sélection + Visualisation //

// ------------------------------------------------------------------ //

exec(get_absolute_file_path("selection_benchmark.sce") + "ga_core.sci", -1);

// === Paramètres généraux ===
bounds = [-1, 2];
pop_size = 50;
generations = 200;
crossover_rate = 0.8;
mutation_rate = 0.01;
runs = 20;
methods = ["roulette", "tournoi", "rang"];
n_methods = size(methods, "*"); 


results = zeros(n_methods, 3); 
for i = 1:n_methods
    method = methods(i);
    total_fit = 0; total_time = 0; success = 0;

    for r = 1:runs
        tic();
        [best_x, best_f] = genetic_algorithm(objective_function, bounds, pop_size, generations, crossover_rate, mutation_rate, method);
        t = toc();
        total_fit = total_fit + best_f;
        total_time = total_time + t;
        if best_f >= 2.8 then success = success + 1; end
    end

    results(i,1) = total_fit / runs;
    results(i,2) = total_time / runs;
    results(i,3) = success / runs;
end

// === Affichage tabulaire ===
disp("Méthode     Fitness Moyenne     Temps (s)     Taux de succès");
for i = 1:n_methods
    printf("%-10s    %.4f           %.3f           %.2f\n", methods(i), results(i,1), results(i,2), results(i,3));
end

// === Visualisation ===


// Fitness moyenne
figure(); clf();
b = bar(results(:,1));

// Réglages visibles
title("Comparaison des méthodes de sélection", "fontsize", 4);
xlabel("Méthodes", "fontsize", 4);
ylabel("Fitness moyenne", "fontsize", 4);

// Axes
ax = gca();
ax.grid = [1 1];        
ax.font_size = 4;       
ax.thickness = 2;       
ax.x_ticks = tlist(["ticks", "locations", "labels"], (1:n_methods)', methods');
b.thickness = 4;        


// Temps moyen
figure(); clf();
b = bar(results(:,2));

title("Temps moyen selon la méthode", "fontsize", 4);
xlabel("Méthodes", "fontsize", 4);
ylabel("Temps (s)", "fontsize", 4);

ax = gca();
ax.grid = [1 1];
ax.font_size = 4;
ax.thickness = 2;
ax.x_ticks = tlist(["ticks", "locations", "labels"], (1:n_methods)', methods');

b.thickness = 4;

// Taux d'accés
figure(); clf();
b = bar(results(:,3));

title("Taux de succès par méthode", "fontsize", 4);
xlabel("Méthodes", "fontsize", 4);
ylabel("Taux de succès", "fontsize", 4);

ax = gca();
ax.grid = [1 1];
ax.font_size = 4;
ax.thickness = 2;
ax.x_ticks = tlist(["ticks", "locations", "labels"], (1:n_methods)', methods');

b.thickness = 4;
