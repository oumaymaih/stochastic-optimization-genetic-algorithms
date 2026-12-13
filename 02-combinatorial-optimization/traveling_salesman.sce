//---------------------------------------------------------------
// Problème 2 : TSP 
//---------------------------------------------------------------

function distance = tsp_distance(route, distances)
    n = length(route);
    distance = 0;
    for i = 1:n-1
        distance = distance + distances(route(i), route(i+1));
    end
    distance = distance + distances(route(n), route(1));
endfunction

function population = initialize_tsp_population(pop_size, n_cities)
    population = zeros(pop_size, n_cities);
    for i = 1:pop_size
        population(i,:) = grand(1,"prm",1:n_cities);
    end
endfunction

function offspring = tsp_crossover(parent1, parent2)
    n = length(parent1);
    offspring = zeros(1,n);
    point1 = ceil(rand()*(n-1));
    point2 = point1 + ceil(rand()*(n-point1));
    offspring(point1:point2) = parent1(point1:point2);
    current_pos = 1;
    for i = 1:n
        city = parent2(i);
        if sum(offspring == city) == 0 then
            if current_pos == point1 then current_pos = point2+1; end
            if current_pos>n then break; end
            offspring(current_pos) = city;
            current_pos = current_pos + 1;
        end
    end
endfunction

function mutated = tsp_mutation(route, mutation_rate)
    mutated = route;
    n = length(route);
    if rand()<mutation_rate then
        point1 = ceil(rand()*(n-1));
        point2 = point1 + ceil(rand()*(n-point1));
        mutated(point1:point2) = route(point2:-1:point1);
    end
endfunction

function selected = tournament_selection(pop, fitness, tsize)
    [pop_size, n_cols] = size(pop);
    selected = zeros(pop_size,n_cols);
    for k = 1:pop_size
        pool = grand(1,'prm',1:pop_size);
        pool = pool(1:tsize);
        [best_val, idx_rel] = max(fitness(pool));
        idx = pool(idx_rel);
        selected(k,:) = pop(idx,:);
    end
endfunction

// --- AG TSP ---
function [best_route, best_distance, history, stabilization_gen] = genetic_tsp(distances,pop_size,generations,pc,pm,tournament_size)

    n_cities = size(distances,1);
    population = initialize_tsp_population(pop_size, n_cities);

    best_distance = %inf;
    best_route = zeros(1,n_cities);
    history = zeros(generations,1);

    printf("\n============= MÉTHODE : tournoi =============\n");

    for gen = 1:generations

        // ---- Calcul des distances & fitness ----
        dist_total = zeros(pop_size,1);
        fitness = zeros(pop_size,1);

        for i = 1:pop_size
            dist_total(i) = tsp_distance(population(i,:),distances);
            fitness(i) = 1 / dist_total(i);
        end

        // meilleur individu de la génération
        [best_fit_gen, best_idx_gen] = max(fitness);
        current_best_dist = dist_total(best_idx_gen);

        // ---- Mise à jour du meilleur global ----
        if current_best_dist < best_distance then
            best_distance = current_best_dist;
            best_route = population(best_idx_gen,:);
        end

        history(gen) = best_distance;

        // ---- Affichage style demandé ----
        printf("Génération %2d : distance = %0.5f , meilleure distance = %0.5f , fitness = %0.5f\n", ...
                gen, current_best_dist, best_distance, best_fit_gen);

        // ---- Sélection / croisement / mutation ----
        parents = tournament_selection(population,fitness,tournament_size);
        offspring = parents;

        for i = 1:2:pop_size-1
            if rand() < pc then
                offspring(i,:) = tsp_crossover(parents(i,:),parents(i+1,:));
                offspring(i+1,:) = tsp_crossover(parents(i+1,:),parents(i,:));
            end
        end

        for i = 1:pop_size
            offspring(i,:) = tsp_mutation(offspring(i,:),pm);
        end

        // Élitisime
        offspring(1,:) = population(best_idx_gen,:);

        population = offspring;
    end

    // ---- Détection stabilisation ----
    stability_window = 3;
    stabilization_gen = -1;

    for g = stability_window+1 : generations
        if history(g) == history(g - stability_window) then
            stabilization_gen = g;
            break;
        end
    end

    if stabilization_gen <> -1 then
        printf("\n--> Distance stabilisée à la génération %d : %0.5f\n", ...
                stabilization_gen, best_distance);
    else
        printf("\n--> La distance ne s est pas stabilisée.\n");
    end

endfunction


//---------------------------------------------------------------
// Programme principal - MEILLEURE EXECUTION + GRAPHE 3D
//---------------------------------------------------------------
n_cities = 10;
coords = rand(n_cities,2)*100;

// Matrice des distances symétrique
distances = zeros(n_cities,n_cities);
for i = 1:n_cities
    for j = 1:n_cities
        distances(i,j) = sqrt((coords(i,1)-coords(j,1))^2 + (coords(i,2)-coords(j,2))^2);
    end
end

pop_size = 50;
generations = 20;
tournament_size = 3;

// --- RECHERCHE DE LA MEILLEURE EXECUTION ---
printf("=== RECHERCHE DE LA MEILLEURE EXECUTION ===\n");
pc = 0.8;
pm = 0.1;

// Exécuter plusieurs fois et garder la meilleure
num_runs = 5;
best_overall_distance = %inf;
best_overall_route = [];
best_history = [];

for run = 1:num_runs
    printf("\n--- Exécution %d/%d ---\n", run, num_runs);
    [best_route, best_distance, history, stabilization_gen] = genetic_tsp(distances, pop_size, generations, pc, pm, tournament_size);
    
    if best_distance < best_overall_distance then
        best_overall_distance = best_distance;
        best_overall_route = best_route;
        best_history = history;
        printf("*** NOUVELLE MEILLEURE SOLUTION: %f ***\n", best_distance);
    end
end

// Affichage des résultats de la meilleure exécution
printf("\n=== RÉSULTATS DE LA MEILLEURE EXECUTION ===\n");
printf("Meilleure distance trouvée: %f\n", best_overall_distance);
printf("Meilleur chemin: "); disp(best_overall_route);

// Graphe de convergence de la MEILLEURE exécution
scf(0);
plot(1:generations, best_history, 'b-', 'LineWidth', 2);
xlabel("Génération");
ylabel("Distance");
title("Convergence - Meilleure exécution");


// Tracé du chemin optimal de la MEILLEURE exécution
scf(1);
x = coords(best_overall_route,1);
y = coords(best_overall_route,2);
x_cycle = [x; x(1)];
y_cycle = [y; y(1)];

plot(x_cycle, y_cycle, '-o', 'LineWidth', 2, 'MarkerSize', 6);
title("Meilleur chemin - Meilleure exécution");
xlabel("X"); ylabel("Y");


for k = 1:length(best_overall_route)
    xnumb(x(k), y(k), best_overall_route(k));
end

// --- GRAPHE 3D AVEC MEILLEURES VALEURS ---
printf("\n=== CALCUL POUR GRAPHE 3D ===\n");
pc_list = [0.6 0.8 1.0];
pm_list = [0.05 0.1 0.2];
BestMatrix = zeros(length(pc_list), length(pm_list));

// Exécutions pour le graphe 3D - garder les meilleures valeurs
for i = 1:length(pc_list)
    for j = 1:length(pm_list)
        run_best = zeros(3,1); // 3 exécutions par combinaison
        for k = 1:3
            [br, bd, hist] = genetic_tsp(distances, pop_size, generations, pc_list(i), pm_list(j), tournament_size);
            run_best(k) = bd;
        end
        // Prendre la meilleure valeur parmi les exécutions
        BestMatrix(i,j) = min(run_best);
        printf("pc=%0.1f, pm=%0.2f -> meilleure distance: %f\n", pc_list(i), pm_list(j), BestMatrix(i,j));
    end
end

printf("\nMatrice des MEILLEURES distances (PC x PM) :\n");
disp(BestMatrix);

// GRAPHE 3D avec les meilleures valeurs
scf(2);
[PC_grid, PM_grid] = ndgrid(pc_list, pm_list);
surf(PC_grid, PM_grid, BestMatrix);
xlabel("Taux de crossover (pc)");
ylabel("Taux de mutation (pm)");
zlabel("Meilleure distance");
title("Influence des paramètres pc et pm (meilleures valeurs)");


printf("\n=== TERMINÉ ===\n");
printf("Graphique 0: Convergence MEILLEURE exécution\n");
printf("Graphique 1: Meilleur chemin MEILLEURE exécution\n");
printf("Graphique 2: Graphe 3D influence paramètres (meilleures valeurs)\n");
printf("Meilleure distance globale: %f\n", best_overall_distance);
