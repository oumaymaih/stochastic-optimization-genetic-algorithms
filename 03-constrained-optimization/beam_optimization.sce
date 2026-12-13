//---------------------------------------------------------------
// Problème 3 : Conception optimale d’une poutre 
//---------------------------------------------------------------

// === 1. Fonction objectif ====================================
function [fitness, constraints] = beam_design(x)
    b = x(1);
    h = x(2);

    // Paramètres physiques
    L = 5; 
    F = 10000;
    rho = 7800; 
    E = 2e11;
    sigma_max = 250e6; 
    delta_max = 0.01;

    // Poids
    weight = rho * b * h * L;

    // Contraintes mécaniques
    I = b * h^3 / 12;
    sigma = 6 * F * L / (b * h^2);
    delta = F * L^3 / (3 * E * I);

    // Pénalités (si contraintes violées)
    penalty = 0;
    if sigma > sigma_max then
        penalty = penalty + 1e6 * (sigma - sigma_max);
    end
    if delta > delta_max then
        penalty = penalty + 1e6 * (delta - delta_max);
    end

    fitness = weight + penalty;
    constraints = [sigma, delta];
endfunction


// === 2. Bornes sur les variables ==============================
function [lb, ub] = beam_bounds()
    lb = [0.01, 0.01];
    ub = [0.50, 0.50];
endfunction


// === 3. Initialisation de la population =======================
function pop = init_population(pop_size, lb, ub)
    nvar = length(lb);
    pop = zeros(pop_size, nvar);
    for i = 1:pop_size
        pop(i,:) = lb + rand(1, nvar) .* (ub - lb);
    end
endfunction


// === 4. Fonctions utilitaires =================================
function x = apply_bounds(x, lb, ub)
    x = max(x, lb);
    x = min(x, ub);
endfunction

function child = arithmetic_crossover(p1, p2)
    alpha = rand();
    child = alpha * p1 + (1 - alpha) * p2;
endfunction

function child = adaptive_mutation(child, lb, ub, gen, max_gen, base_mut_rate, base_mut_amp)
    nvar = length(child);
    if max_gen > 1 then
        factor = 1 - (gen - 1) / (max_gen - 1);
    else
        factor = 1;
    end
    pm = base_mut_rate * factor;
    amp = base_mut_amp * factor;

    for j = 1:nvar
        if rand() < pm then
            range = ub(j) - lb(j);
            delta = (2 * rand() - 1) * amp * range;
            child(j) = child(j) + delta;
        end
    end

    child = apply_bounds(child, lb, ub);
endfunction


// === 5. Méthodes de sélection =================================
function selected = roulette_selection(pop, fit)
    pop_size = size(pop, 1);
    nvar = size(pop, 2);
    selected = zeros(pop_size, nvar);

    scores = 1 ./ (1 + fit);
    scores(scores < 0) = 0;
    total = sum(scores);
    if total == 0 then
        for i = 1:pop_size
            idx = grand(1, 1, "uin", 1, pop_size);
            selected(i,:) = pop(idx,:);
        end
        return;
    end

    probs = scores / total;
    cum = cumsum(probs);

    for i = 1:pop_size
        r = rand();
        idx = find(cum >= r, 1);
        if idx == [] then idx = pop_size; end
        selected(i,:) = pop(idx,:);
    end
endfunction


function selected = tournament_selection(pop, fit, tsize)
    pop_size = size(pop, 1);
    nvar = size(pop, 2);
    selected = zeros(pop_size, nvar);

    for i = 1:pop_size
        contestants = grand(1, tsize, "uin", 1, pop_size);
        [best, loc] = min(fit(contestants));
        selected(i,:) = pop(contestants(loc),:);
    end
endfunction


function selected = rank_selection(pop, fit)
    pop_size = size(pop, 1);
    nvar = size(pop, 2);
    selected = zeros(pop_size, nvar);

    [sorted_fit, idx] = gsort(fit, "g", "i");
    ranks = (1:pop_size)';
    weights = pop_size - ranks + 1;
    probs = weights / sum(weights);
    cum = cumsum(probs);

    for i = 1:pop_size
        r = rand();
        idx_rank = find(cum >= r, 1);
        if idx_rank == [] then idx_rank = pop_size; end
        real_idx = idx(idx_rank);
        selected(i,:) = pop(real_idx,:);
    end
endfunction


// === 6. Algorithme génétique principal =======================
function [best_x, best_f, best_hist, b_hist, h_hist] = genetic_algorithm_beam(sel_method, pop_size, max_gen, pc, mut_rate)
    [lb, ub] = beam_bounds();
    nelite = 1;
    base_mut_amp = 0.25;
    tournament_size = 3;

    pop = init_population(pop_size, lb, ub);
    fit = zeros(pop_size, 1);
    for i = 1:pop_size
        [fi, cons] = beam_design(pop(i,:));
        fit(i) = fi;
    end

    best_hist = zeros(max_gen, 1);
    b_hist = zeros(max_gen, 1);
    h_hist = zeros(max_gen, 1);

    for gen = 1:max_gen
        [sorted_fit, idx] = gsort(fit, "g", "i");
        elites = pop(idx(1:nelite), :);
        elites_fit = sorted_fit(1:nelite);

        sm = convstr(sel_method, "l");
        if sm == "roulette" then
            parents = roulette_selection(pop, fit);
        elseif sm == "tournament" then
            parents = tournament_selection(pop, fit, tournament_size);
        elseif sm == "rank" then
            parents = rank_selection(pop, fit);
        else
            error("Méthode inconnue : " + sel_method);
        end

        pop_new = zeros(pop_size, 2);
        fit_new = zeros(pop_size, 1);
        pop_new(1:nelite, :) = elites;
        fit_new(1:nelite) = elites_fit;

        idx_p = 1;
        i = nelite + 1;
        while i <= pop_size
            p1 = parents(idx_p, :);
            idx_p = idx_p + 1;
            if idx_p > pop_size then idx_p = 1; end

            p2 = parents(idx_p, :);
            idx_p = idx_p + 1;
            if idx_p > pop_size then idx_p = 1; end

            if rand() < pc then
                c1 = arithmetic_crossover(p1, p2);
                c2 = arithmetic_crossover(p2, p1);
            else
                c1 = p1;
                c2 = p2;
            end

            c1 = adaptive_mutation(c1, lb, ub, gen, max_gen, mut_rate, base_mut_amp);
            c2 = adaptive_mutation(c2, lb, ub, gen, max_gen, mut_rate, base_mut_amp);

            pop_new(i, :) = c1;
            [f1, cns] = beam_design(c1);
            fit_new(i) = f1;

            if i + 1 <= pop_size then
                pop_new(i+1, :) = c2;
                [f2, cns] = beam_design(c2);
                fit_new(i+1) = f2;
            end
            i = i + 2;
        end

        pop = pop_new;
        fit = fit_new;
        [best_hist(gen), idx_best] = min(fit);
        b_hist(gen) = pop(idx_best, 1);
        h_hist(gen) = pop(idx_best, 2);
    end

    [best_f, idx_final] = min(fit);
    best_x = pop(idx_final, :);
endfunction
// === Fonction spéciale : log des 10 premières générations ===
function log_first10_generations(method)
    disp(" ");
    disp("======== MÉTHODE : " + method + " ========");

    [lb, ub] = beam_bounds();
    pop_size = 40;
    max_gen = 10;
    pc = 0.9;
    mut_rate = 0.2;
    tournament_size = 3;
    base_mut_amp = 0.25;

    pop = init_population(pop_size, lb, ub);
    fit = zeros(pop_size,1);

    for i = 1:pop_size
        [fi, cons] = beam_design(pop(i,:));
        fit(i) = fi;
    end

    best_global = %inf;
    best_b = 0;
    best_h = 0;
    best_gen = 1;

    for gen = 1:max_gen
        // Sélection
        if method == "roulette" then
            parents = roulette_selection(pop, fit);
        elseif method == "tournament" then
            parents = tournament_selection(pop, fit, tournament_size);
        else
            parents = rank_selection(pop, fit);
        end

        // Trouver le meilleur individu
        [best_f, idx_best] = min(fit);
        bb = pop(idx_best,1);
        hh = pop(idx_best,2);

        mprintf("Génération %d : b = %.5f , h = %.5f , fitness = %.5f\n", ...
                 gen, bb, hh, best_f);

        if best_f < best_global then
            best_global = best_f;
            best_b = bb;
            best_h = hh;
            best_gen = gen;
        end

        // Évolution
        pop_new = pop;
        idx_p = 1;

        for k = 1:2:pop_size
            p1 = parents(idx_p,:); idx_p = idx_p + 1;
            if idx_p > pop_size then idx_p = 1; end

            p2 = parents(idx_p,:); idx_p = idx_p + 1;
            if idx_p > pop_size then idx_p = 1; end

            if rand() < pc then
                c1 = arithmetic_crossover(p1,p2);
                c2 = arithmetic_crossover(p2,p1);
            else
                c1 = p1;
                c2 = p2;
            end

            c1 = adaptive_mutation(c1, lb, ub, gen, max_gen, mut_rate, base_mut_amp);
            c2 = adaptive_mutation(c2, lb, ub, gen, max_gen, mut_rate, base_mut_amp);

            pop_new(k,:) = c1;
            if k+1 <= pop_size then pop_new(k+1,:) = c2; end
        end

        pop = pop_new;

        for i = 1:pop_size
            [fi, cons] = beam_design(pop(i,:));
            fit(i) = fi;
        end
    end

    mprintf("--> Solution optimale trouvée à la génération %d : b=%.5f , h=%.5f , fitness=%.5f\n", ...
              best_gen, best_b, best_h, best_global);
endfunction

disp("==== EVOLUTION DES 10 PREMIÈRES GÉNÉRATIONS ====");
log_first10_generations("roulette");
log_first10_generations("tournament");
log_first10_generations("rank");

// === 7. Analyse comparative ==================================
disp("==== ANALYSE COMPARATIVE DES METHODES ====");
methods = ["roulette", "tournament", "rank"];
n_methods = size(methods, "*");
results = zeros(n_methods, 3);
best_x_methods = zeros(n_methods, 2);

pop_size = 40;
generations = 150;
pc = 0.9;
mut_rate = 0.2;
runs = 3;

for i = 1:n_methods
    m = methods(i);
    best_val = %inf;
    best_vec = [0, 0];
    vals = zeros(runs, 1);
    times = zeros(runs, 1);
    success = 0;

    for r = 1:runs
        tic();
        [bx, bf, hist] = genetic_algorithm_beam(m, pop_size, generations, pc, mut_rate);
        t = toc();

        vals(r) = bf;
        times(r) = t;

        [fcheck, cons] = beam_design(bx);
        if (cons(1) <= 250e6) & (cons(2) <= 0.01) then
            success = success + 1;
        end

        if bf < best_val then
            best_val = bf;
            best_vec = bx;
        end
    end

    results(i, 1) = best_val;
    results(i, 2) = mean(times);
    results(i, 3) = success / runs;
    best_x_methods(i, :) = best_vec;

    [ff, cons_best] = beam_design(best_vec);
    w = 7800 * best_vec(1) * best_vec(2) * 5;

    mprintf("\n--- %s ---\n", m);
    mprintf("b = %.5f m, h = %.5f m, poids ≈ %.2f kg\n", best_vec(1), best_vec(2), w);
    mprintf("σ = %.2e Pa, δ = %.3e m\n", cons_best(1), cons_best(2));
    mprintf("Meilleure fitness = %.4f\n", best_val);
    mprintf("Taux de succès = %.2f, Temps moyen = %.3f s\n", results(i,3), results(i,2));
end

disp("=== Tableau récapitulatif des méthodes ===");
header = ["Méthode","Meilleure fitness","Temps moyen (s)","Taux succès"];
tab = [methods', string(results(:,1)), string(results(:,2)), string(results(:,3))];
disp([header; tab]);



// === 9. Graphique comparatif (barres) =======================
figure;
bar(results(:,1));
xtitle("Comparaison des méthodes de sélection", "Méthode de sélection", "Meilleure fitness (poids pénalisé)");
gca().x_ticks = tlist(["ticks","locations","labels"], (1:n_methods)', methods');
gca().box = "on";


// === 10. Convergence des trois méthodes =====================
figure;
hist_all = zeros(n_methods, generations);
for i = 1:n_methods
    [bx, bf, hist] = genetic_algorithm_beam(methods(i), pop_size, generations, pc, mut_rate);
    hist_all(i, :) = hist';
end

plot(hist_all');
legend(methods(1), methods(2), methods(3));
title("Convergence des trois méthodes de sélection");
xlabel("Générations");
ylabel("Meilleure fitness");


// === 11. Étude paramétrique ================================
disp("==== ETUDE PARAMETRIQUE (pc, pm) avec sélection tournoi ====");
crossover_rates = [0.6, 0.7, 0.8, 0.9];
mutation_rates = [0.01, 0.05, 0.1, 0.2];
param_results = zeros(length(crossover_rates), length(mutation_rates));

for i = 1:length(crossover_rates)
    for j = 1:length(mutation_rates)
        [bx, bf, hist] = genetic_algorithm_beam("tournament", pop_size, generations, crossover_rates(i), mutation_rates(j));
        param_results(i, j) = bf;
    end
end

disp("Matrice des meilleures fitness (lignes=pc, colonnes=pm) :");
disp(param_results);

figure;
Matplot(param_results);
title("Influence de pc et pm sur la meilleure fitness (sélection tournoi)");
xlabel("Indices pm (colonnes)");
ylabel("Indices pc (lignes)");
colorbar();


// === 11.b Analyse complémentaire (temps, succès, combiné) ===
disp("==== ANALYSE COMPLÉMENTAIRE : influence sur le temps et le taux de succès ====");

// On réutilise les mêmes méthodes
methods = ["roulette", "tournament", "rank"];
nm = size(methods, "*"); // nombre de méthodes

// On utilise des listes pour stocker les matrices (pc x pm) pour chaque méthode
param_fitness = list();
param_time    = list();
param_success = list();

for m = 1:nm
    method = methods(m);
    disp(">>> Méthode : " + method);

    // Matrices 2D pour cette méthode (lignes = pc, colonnes = pm)
    fit_mat  = zeros(length(crossover_rates), length(mutation_rates));
    time_mat = zeros(length(crossover_rates), length(mutation_rates));
    succ_mat = zeros(length(crossover_rates), length(mutation_rates));

    for i = 1:length(crossover_rates)
        for j = 1:length(mutation_rates)
            tic();
            [bx, bf, hist] = genetic_algorithm_beam(method, pop_size, generations, crossover_rates(i), mutation_rates(j));
            elapsed = toc();

            [dummy, cons] = beam_design(bx);
            success = 0;
            if (cons(1) <= 250e6) & (cons(2) <= 0.01) then
                success = 1;
            end

            fit_mat(i,j)  = bf;
            time_mat(i,j) = elapsed;
            succ_mat(i,j) = success;
        end
    end

    // Stockage dans les listes
    param_fitness(m) = fit_mat;
    param_time(m)    = time_mat;
    param_success(m) = succ_mat;
end

// Calcul des moyennes globales (sur toutes les combinaisons pc, pm)
mean_fit     = zeros(nm,1);
mean_time    = zeros(nm,1);
mean_success = zeros(nm,1);

for m = 1:nm
    fm = param_fitness(m);
    tm = param_time(m);
    sm = param_success(m);

    mean_fit(m)     = mean(fm);      // moyenne de tous les bf
    mean_time(m)    = mean(tm);      // moyenne des temps
    mean_success(m) = mean(sm);      // proportion moyenne de succès
end

// === Graphe 1 : Temps moyen par méthode ===
figure;
bar(mean_time, 'green');
xtitle("Influence de pc et pm - Temps moyen par méthode", "Méthodes", "Temps moyen (s)");
gca().x_ticks = tlist(["ticks","locations","labels"], (1:nm)', methods');
gca().box = "on";

// === Graphe 2 : Taux de succès moyen par méthode ===
figure;
bar(mean_success, 'magenta');
xtitle("Influence de pc et pm - Taux de succès moyen", "Méthodes", "Taux de succès moyen");
gca().x_ticks = tlist(["ticks","locations","labels"], (1:nm)', methods');
gca().box = "on";

// === Graphe 3 : Vue combinée (fitness, temps, succès) ===
figure;
x = 1:nm;
plot(x, mean_fit, '-ob');           // fitness moyenne brute
plot(x, mean_time * 100, '-sg');    // temps moyen, mis à l'échelle
plot(x, mean_success * 500, '-*m'); // succès, mis à l'échelle
legend(["Fitness moyenne","Temps moyen (x100)","Taux succès (x500)"]);
xtitle("Comparaison combinée - Influence de pc et pm", "Méthodes", "Valeurs relatives");
gca().x_ticks = tlist(["ticks","locations","labels"], (1:nm)', methods');
gca().box = "on";
disp("==== ANALYSE COMPLÉMENTAIRE : influence sur le temps et le taux de succès ====");
// === Graphe supplémentaire : influence séparée de pc et pm ===

// --- Influence du taux de croisement (pc) ---
mean_fitness_pc = mean(param_results, "c"); // moyenne par colonne (pm)
figure;
plot(crossover_rates, mean_fitness_pc, '-ob');
title("Influence du taux de croisement pc sur la meilleure fitness");
xlabel("Taux de croisement pc");
ylabel("Fitness moyenne");
xgrid();

// --- Influence du taux de mutation (pm) ---
mean_fitness_pm = mean(param_results, "r"); // moyenne par ligne (pc)
figure;
plot(mutation_rates, mean_fitness_pm, '-sr');
title("Influence du taux de mutation pm sur la meilleure fitness");
xlabel("Taux de mutation pm");
ylabel("Fitness moyenne");
xgrid();
// === Visualisation 3D : Surface d'influence de pc et pm ===
figure;
[Pc, Pm] = ndgrid(crossover_rates, mutation_rates);
surf(Pm, Pc, param_results);
title("Surface 3D - Influence conjointe de pc et pm sur la meilleure fitness");
xlabel("Taux de mutation pm");
ylabel("Taux de croisement pc");
zlabel("Fitness moyenne");
xgrid();
///////////////////////////////////////////////////////////////////////////////
//  === AJOUT FINAL ===
//  1) Évolution de b et h pendant les 10 premières générations
//  2) Affichage de la génération où b et h optimaux ont été trouvés
///////////////////////////////////////////////////////////////////////////////

disp("=== ANALYSE SUR LES 10 PREMIÈRES GÉNÉRATIONS ===");

methods = ["roulette", "tournament", "rank"];
n_methods = size(methods, "*");
gen_to_display = 10;

figure;
for m = 1:n_methods
    method = methods(m);

    // Récupérer les historiques de fitness et des dimensions lors de la même exécution.
    [best_x, best_f, best_hist, b_hist, h_hist] = ...
        genetic_algorithm_beam(method, pop_size, generations, pc, mut_rate);

    // --- Graphique b ---
    subplot(n_methods, 2, 2*m - 1);
    plot(1:gen_to_display, b_hist(1:gen_to_display));
    title("Évolution de b (10 premières générations) - " + method);
    xlabel("Génération");
    ylabel("b");

    // --- Graphique h ---
    subplot(n_methods, 2, 2*m);
    plot(1:gen_to_display, h_hist(1:gen_to_display));
    title("Évolution de h (10 premières générations) - " + method);
    xlabel("Génération");
    ylabel("h");

    // === Trouver la génération où le meilleur fitness apparaît ===
    [best_value, best_generation] = min(best_hist);

    mprintf("\n>>> %s : b_opt=%.5f , h_opt=%.5f atteints à la génération %d\n", ...
            method, best_x(1), best_x(2), best_generation);
end
