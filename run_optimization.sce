exec(get_absolute_file_path("run_optimization.sce") + "ga_core.sci", -1);

// Paramètres d’exécution
bounds = [-1, 2];
pop_size = 50;
generations = 200;
crossover_rate = 0.8;
mutation_rate = 0.01;

// Exécution
[best_x, best_f] = genetic_algorithm(objective_function, bounds, pop_size, generations, crossover_rate, mutation_rate, 'tournoi');

printf("Le x qui maximise f(x) est : %f\n", best_x);
printf("La valeur maximale obtenue f(x) = %f\n", best_f);
