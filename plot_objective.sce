// Problème 1 : Maximisation d'une fonction mathématique //

// Tracé de la fonction à étudier //

// ------------------------------------------------------------------ //
x = linspace(-1, 2, 1000);  // 1000 points pour plus de précision


f = x .* sin(10 * %pi * x) + 1;

// Tracer la courbe
fig = figure();
clf();        
plot(x, f, "b");  
xlabel("x");
ylabel("f(x)");
title("f(x) = x sin(10πx) + 1");
xtitle("f(x) = x sin(10πx) + 1 sur [-1,2]");
xgrid();
