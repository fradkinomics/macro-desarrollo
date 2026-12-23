% ROBUSTEZ_SIGMA_V2  Robustez a sigma con el procedimiento completo para CADA sigma (la version
%   anterior, robustez_sigma.m, usaba la quema de sigma = 0,40 para todos y no reportaba el error
%   estandar ni la convergencia). Reporta tambien como el truncamiento de la grilla cambia la
%   distribucion efectiva de log z respecto de la normal estacionaria sin truncar.
clear; clc;
salida = fopen('salida_robustez_sigma_v2.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg] = cfg_base();
load('resultados_estacionario.mat', 'phi');  phi0 = phi;
rho = 0.90;  sigs = [0.40 0.56 0.40/par.alpha];  RS = cell(3,1);
for k = 1:3
    sig = sigs(k);  [z, g, P] = grilla_moll(rho, sig, 80, 6, 1.645);
    sd = sig/sqrt(1 - rho^2);  lz = log(z);  m = g'*lz;  s = sqrt(g'*(lz - m).^2);
    pr('\n--- sigma = %.4f: desvio estacionario de log z sin truncar %.4f; en la grilla: media %.4f, desvio %.4f (%.1f%% del teorico)\n', ...
       sig, sd, m, s, 100*s/sd);
    pr('    z_max/z_mediana = %.3f; masa en el tipo mas alto %.4f\n', z(end)/exp(interp1(cumsum(g), lz, 0.5)), g(end));
    RS{k} = procedimiento_completo(z, g, P, lam, par, ep, q, phi0, cfg);
    imprimir_R(pr, sprintf('sigma = %.4f', sig), RS{k}, phi0);
end
save('resultados_robustez_sigma_v2.mat', 'RS', 'sigs');
fclose(salida);
