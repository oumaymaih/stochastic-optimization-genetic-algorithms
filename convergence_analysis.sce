// Problème 1 : Maximisation d'une fonction mathématique //

// Analyse de Convergence //

// ------------------------------------------------------------------ //

exec(get_absolute_file_path("convergence_analysis.sce") + "ga_core.sci", -1);

clear GA_history;
global GA_history;

methods = ["roulette", "tournoi", "rang"];
colors  = ["blue", "red", "green"];  
pop_size = 50;
generations = 200;
bounds = [-1, 2];
crossover_rate = 0.8;
mutation_rate = 0.01;

f = figure();
clf();
ax = gca();
ax.auto_clear = "off";  

for k = 1:length(methods)

    method = methods(k);  

    clear GA_history;
    global GA_history;

    [bx, bf] = genetic_algorithm(objective_function, bounds, ...
                                 pop_size, generations, ...
                                 crossover_rate, mutation_rate, method);

    hist = GA_history;

    plot(1:generations, hist, "LineWidth", 2, "Color", colors(k));
end

title("Comparaison des courbes de convergence");
xlabel("Générations");
ylabel("Meilleure fitness");
legend(methods);
