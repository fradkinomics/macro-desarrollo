% SENS_RHO_V3  Sensibilidad a rho con sigma principal 0,40/alpha (reemplaza sens_rho_v2.m, que
%   fijaba la varianza de largo plazo de sigma = 0,40). Varianza de largo plazo fija en la del
%   principal: v0 = sigma^2/(1 - 0,90^2), y sigma(rho) = sqrt(v0*(1 - rho^2)), como Moll (Fig. 2).
%   Procedimiento completo para cada rho (procedimiento_completo.m), phi fijo = phi principal.
%   Se puede repartir en varios procesos: definir antes rhos (vector) y etiqueta (texto);
%   cada proceso guarda salida_sens_rho_v3_<etiqueta>.txt y resultados_sens_rho_v3_<etiqueta>.mat;
%   juntar_rho_v3.m arma la tabla y la figura. rho = 0,90 no se corre: es el principal.
clearvars -except rhos etiqueta; clc;
if exist('rhos', 'var') == 0, rhos = [0.75 0.79 0.85 0.95 0.97]; end
if exist('etiqueta', 'var') == 0, etiqueta = 'prioridad'; end
salida = fopen(['salida_sens_rho_v3_' etiqueta '.txt'], 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg, pz] = cfg_principal();
S = load('resultados_robustez_sigma_v2.mat', 'RS');  phi0 = S.RS{3}.phi;
v0 = pz.sig^2/(1 - pz.rho^2);
nr = numel(rhos);  RR = cell(nr,1);  ME = cell(nr,1);
for k = 1:nr
    rho = rhos(k);  sig = sqrt(v0*(1 - rho^2));
    [z, g, P] = grilla_moll(rho, sig, pz.n, pz.mlo, pz.mhi);
    ME{k} = momentos_efectivos(z, g, P, par.alpha);
    t1 = tic;  R = procedimiento_completo(z, g, P, lam, par, ep, q, phi0, cfg);  RR{k} = R;
    imprimir_R(pr, sprintf('rho = %.2f (sigma %.4f; persistencia efectiva %.4f; desvio innov. log A %.4f)', rho, sig, ME{k}.rho_ef, par.alpha*ME{k}.sd_lz*sqrt(1 - ME{k}.rho_ef^2)), R, phi0);
    pr('   (%.0f segundos)\n', toc(t1));
end
save(['resultados_sens_rho_v3_' etiqueta '.mat'], 'rhos', 'RR', 'ME', 'phi0', 'v0');
fclose(salida);
