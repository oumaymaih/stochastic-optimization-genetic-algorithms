
// Problème 1 : Maximisation d'une fonction mathématique //

// Code Principal //

// ------------------------------------------------------------------ //

function y = objective_function(x)
    // Fonction objectif à maximiser
    y = x * sin(10 * %pi * x) + 1.0;
endfunction

function population = initialize_population(pop_size, chrom_length, bounds)
    // Initialisation aléatoire de la population
    population = zeros(pop_size, chrom_length);
    for i = 1:pop_size
        population(i,:) = bounds(1) + (bounds(2)-bounds(1)) * rand(1, chrom_length);
    end
endfunction

function fitness = evaluate_fitness(population, fobj)
    // Évaluation de la fitness de chaque individu
    pop_size = size(population, 1);
    fitness = zeros(pop_size, 1);
    for i = 1:pop_size
        fitness(i) = fobj(population(i));
    end
endfunction

function selected = selection(population, fitness, method)

    pop_size = size(population, 1);
    selected = zeros(pop_size, size(population, 2));

    // === MÉTHODE 1 : ROULETTE ===
    if method == 'roulette' then
        // La roulette nécessite des poids non négatifs.
        scores = fitness;
        if min(scores) < 0 then
            scores = scores - min(scores);
        end
        total_fit = sum(scores);
        if total_fit == 0 then
            prob = ones(pop_size, 1) / pop_size;
        else
            prob = scores / total_fit;
        end
        cumulative_prob = cumsum(prob);

        for i = 1:pop_size
            r = rand();
            idx = find(cumulative_prob >= r, 1);
            if idx == [] then idx = pop_size; end
            selected(i,:) = population(idx,:);
        end

    // === MÉTHODE 2 : TOURNOI ===
    elseif method == 'tournoi' then
        tournament_size = 3;
        for i = 1:pop_size
            contestants = grand(1, "prm", 1:pop_size);
            contestants = contestants(1:tournament_size);
            [best_fit, best_idx_local] = max(fitness(contestants));
            winner_index = contestants(best_idx_local);
            selected(i,:) = population(winner_index,:);
        end

    // === MÉTHODE 3 : RANG ===
    elseif method == 'rang' then
        [sorted_fit, sorted_idx] = gsort(fitness, 'g');
        ranks = (pop_size:-1:1)';
        prob = ranks / sum(ranks);
        cumulative_prob = cumsum(prob);

        for i = 1:pop_size
            r = rand();
            idx_rank = find(cumulative_prob >= r, 1);
            if idx_rank == [] then idx_rank = pop_size; end
            true_index = sorted_idx(idx_rank);
            selected(i,:) = population(true_index,:);
        end

    // === ERREUR SI MÉTHODE INCONNUE ===
    else
        error("Méthode de sélection inconnue : " + method);
    end
endfunction

function offspring = crossover(parents, crossover_rate)
    pop_size = size(parents, 1);
    chrom_length = size(parents, 2);
    offspring = parents;

    for i = 1:2:pop_size-1
        
        if rand() < crossover_rate then
            
            if chrom_length > 1 then
                // croisement classique pour vecteurs
                crossover_point = ceil(rand() * (chrom_length - 1));
                offspring(i,:)   = [parents(i,1:crossover_point), parents(i+1, crossover_point+1:$)];
                offspring(i+1,:) = [parents(i+1,1:crossover_point), parents(i, crossover_point+1:$)];

            else
                // croisement réel pour 1D
                alpha = rand();
                offspring(i,:) = alpha*parents(i,:) + (1-alpha)*parents(i+1,:);
                offspring(i+1,:) = alpha*parents(i+1,:) + (1-alpha)*parents(i,:);
            end

        end
    end
endfunction



function mutated = mutation(offspring, mutation_rate, bounds)
    // mutation gaussienne
    mutated = offspring;
    for i = 1:size(offspring, 1)
        for j = 1:size(offspring, 2)
            if rand() < mutation_rate then
                mutated(i,j) = mutated(i,j) + 0.1 * (bounds(2) - bounds(1)) * rand(1,1,'normal');
                mutated(i,j) = max(bounds(1), min(bounds(2), mutated(i,j)));
            end
        end
    end
endfunction

function [best_solution, best_fitness] = genetic_algorithm(fobj, bounds, pop_size, generations, crossover_rate, mutation_rate, method)
    // Algorithme génétique complet
    
    chrom_length = 1; // problème 1D

    // Initialisation
    population = initialize_population(pop_size, chrom_length, bounds);
    best_fitness_history = zeros(generations, 1);

    for gen = 1:generations
        // Évaluation
        fitness = evaluate_fitness(population, fobj);

        // Sélection
        parents = selection(population, fitness, method);

        // Croisement
        offspring = crossover(parents, crossover_rate);

        // Mutation
        offspring = mutation(offspring, mutation_rate, bounds);

        // Élitisme : Conservation de 5 % des meilleurs individus 
        elite_count = ceil(0.05 * size(population, 1));
        [sorted_fit, sorted_idx] = gsort(fitness, 'g');
        for k = 1:elite_count
            offspring(k,:) = population(sorted_idx(k),:);
        end

        // Remplacer l’ancienne population
        population = offspring;

        // Sauvegarde du meilleur fitness
        best_fitness_history(gen) = sorted_fit(1);
        
        // rendre accessible à l'extérieur
        global GA_history;
        GA_history = best_fitness_history;

        if modulo(gen, 50) == 0 then
            printf("Generation %d, Best Fitness: %f\n", gen, best_fitness_history(gen));
        end
    end

    // Meilleure solution finale
    fitness = evaluate_fitness(population, fobj);
    [best_fitness, best_idx] = max(fitness);
    best_solution = population(best_idx,:);
endfunction
