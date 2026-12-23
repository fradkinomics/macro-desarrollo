% BKS_ESTACIONARIO  Robustez con el proceso de BKS, con el procedimiento estacionario nuevo.
%   Especificacion de BKS sin cambios respecto de main_rep573.m: Pareto(eta = 4,84) en 40 tipos
%   equiprobables hasta el cuantil 0,999; cada anio el empresario conserva su z con prob. rho = 0,90
%   y si no lo redibuja de la Pareto. Eso equivale a la matriz P = rho*I + (1 - rho)*1*g'.
%   Contrafactual: el estado estacionario sin crisis de BKS. Mismo criterio de precision que Moll.
clear; clc;
salida = fopen('salida_bks_estacionario.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg] = cfg_base();
load('resultados_estacionario.mat', 'phi');  phi0 = phi;
rho = 0.90;  eta = 4.84;  nb = 40;  qmax = 0.999;
[z, g] = grilla_pareto(eta, nb, qmax);
P = rho*eye(nb) + (1 - rho)*ones(nb,1)*g';
R = procedimiento_completo(z, g, P, lam, par, ep, q, phi0, cfg);
imprimir_R(pr, sprintf('BKS (rho %.2f, eta %.2f, %d tipos, qmax %.3f)', rho, eta, nb, qmax), R, phi0);
pr('   Comparacion: procedimiento anterior (main_rep573.m, 5.500 anios, phi principal 0,717 -> 0,632): perdida TFP 8,47%%, Y 14,97%%\n');
save('resultados_bks_estacionario.mat', 'R');
fclose(salida);
