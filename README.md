# Stochastic Optimization using Genetic Algorithms

Academic project in **Stochastic Modeling and Optimization** at ENSA Al Hoceima (2025–2026).

This project implements and benchmarks genetic algorithms in Scilab across three classes of optimization problems: nonlinear continuous optimization, combinatorial optimization, and constrained engineering design. It investigates how selection strategies, crossover and mutation rates affect solution quality, convergence, computational cost, and robustness.

## Project overview

| Problem | Objective | Main methods |
| --- | --- | --- |
| Nonlinear function optimization | Maximize `f(x) = x sin(10πx) + 1` on `[-1, 2]` | Roulette, tournament and rank selection; arithmetic crossover; Gaussian mutation; elitism |
| Traveling Salesman Problem (TSP) | Minimize the length of a closed tour through 10 randomly generated cities | Tournament selection; permutation-preserving crossover; inversion mutation; elitism |
| Constrained beam optimization | Minimize the mass of a rectangular beam while satisfying bending stress and deflection limits | Roulette, tournament and rank selection; arithmetic crossover; adaptive mutation; penalty-based fitness; elitism |

## Experimental methodology

- Compare alternative selection strategies using fitness, execution time and success rates.
- Analyze convergence through the best fitness or tour distance over generations.
- Investigate sensitivity to crossover and mutation rates through parameter sweeps.
- For nonlinear optimization, compare 16 parameter combinations across 30 seeded experimental blocks (480 runs); the random starting state is reset for each combination within a block.
- For constrained beam design, evaluate feasibility using stress and deflection limits rather than fitness alone.

The optimization methods are stochastic: reported solutions are the best solutions found in the experiments, not proofs of global optimality.

## Repository structure

```text
.
├── README.md
├── 01-nonlinear-optimization/
│   ├── ga_core.sci
│   ├── run_optimization.sce
│   ├── plot_objective.sce
│   ├── selection_benchmark.sce
│   ├── convergence_analysis.sce
│   ├── parameter_sensitivity.sce
│   ├── crossover_sensitivity.sce
│   └── mutation_sensitivity.sce
├── 02-combinatorial-optimization/
│   └── traveling_salesman.sce
└── 03-constrained-optimization/
    └── beam_optimization.sce
```

## Getting started

### Requirements

- Scilab with graphical support for plots.
- No external data files are needed; the scripts generate their own experimental inputs.

Open Scilab, set the current directory to the cloned repository, and execute one of the following commands.

### 1. Nonlinear optimization

```scilab
exec("01-nonlinear-optimization/run_optimization.sce", -1);
exec("01-nonlinear-optimization/plot_objective.sce", -1);
exec("01-nonlinear-optimization/selection_benchmark.sce", -1);
exec("01-nonlinear-optimization/convergence_analysis.sce", -1);
exec("01-nonlinear-optimization/parameter_sensitivity.sce", -1);
```

The parameter sensitivity script also invokes the crossover and mutation visualization scripts. These two visualization scripts use the variables created by the parameter study and are not intended to be run in isolation. The selection benchmark uses 20 runs per method; the parameter study uses 30 blocks by default.

### 2. Combinatorial optimization

```scilab
exec("02-combinatorial-optimization/traveling_salesman.sce", -1);
```

The script generates a 10-city instance, computes Euclidean distances, evaluates multiple genetic algorithm runs, and displays the best tour, its convergence curve and a parameter sensitivity surface.

### 3. Constrained optimization

```scilab
exec("03-constrained-optimization/beam_optimization.sce", -1);
```

The script compares three selection strategies and reports the candidate beam dimensions, mass, bending stress, deflection, fitness, execution time and feasibility rate. It also generates convergence and sensitivity plots.

## Reproducibility and maintenance

This repository is organized from the original academic Scilab scripts. Local Windows paths have been replaced by script-relative paths, the main nonlinear algorithm has been separated from its demonstration, and missing plotting dependencies have been removed. The nonlinear experimental settings have been aligned with the documented report (20 runs per selection method and 30 blocks for the parameter study); repeating the selection benchmark separately reproduces the structure of the report's three series, not necessarily its exact numerical results.

Additional static fixes include non-negative roulette selection weights, resetting the random state for each parameter combination within a block, and returning the beam dimension histories requested by the final plotting section.

The original algorithms and French source comments are retained where possible. The reorganized version has been reviewed statically but has not yet been executed in Scilab. Exact results can vary with random initialization and Scilab version; validate the scripts locally before relying on the outputs.

## Contributors

Academic team project:
- Oumayma IHRISSANE
- Douae LAAYOUNI
- Salma BEN AAMMI

Course: Stochastic Modeling and Optimization — ENSA Al Hoceima, 2025–2026.
