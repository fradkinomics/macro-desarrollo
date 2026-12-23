% ESQUINAS_V3  Chequeo de los estados estacionarios de esquina con dos reglas de precios.
%   Para rho = 0,80, 0,84, 0,87 (sigma = 0,40, varianza de largo plazo de la version 2) y para
%   todos los rho de la sensibilidad con el sigma principal nuevo, se calcula el estado
%   estacionario con ee_sin_crisis2 y, si es de esquina, el residuo ||F(W) - W||_1/||W||_1 con
%   (a) paso_m.m, que elige el extremo superior del intervalo de tasas, y (b) paso_m2.m con la
%   tasa de esquina. (a) reproduce el chequeo de la auditoria; (b) muestra que el estado es punto
%   fijo de la ley de movimiento cuando en la esquina exacta se selecciona esa tasa.
clear; clc;
salida = fopen('salida_esquinas_v3.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg, pz] = cfg_principal();
casos = {0.40, [0.80 0.84 0.87], 'sigma 0,40 (version 2)'; pz.sig, 0.75:0.01:0.97, sprintf('sigma %.4f (principal v3)', pz.sig)};
for c = 1:2
    sig0 = casos{c,1};  v0 = sig0^2/(1 - pz.rho^2);
    pr('\n%s, varianza de largo plazo fija:\n rho   tipo      j   r*(%%)    intervalo (%%)        res. paso_m  res. paso_m2  res. mercado\n', casos{c,3});
    for rho = casos{c,2}
        sig = sqrt(v0*(1 - rho^2));  [z, g, P] = grilla_moll(rho, sig, pz.n, pz.mlo, pz.mhi);
        [W, e] = ee_sin_crisis2(g, z, P, lam, par, cfg.tol_ee, cfg.maxit);
        if strcmp(e.tipo, 'esquina')
            W1 = paso_m(W, z, P, lam, par);  [W2, ~, ~, ~, usa] = paso_m2(W, z, P, lam, par, e.r);
            pr(' %.2f  esquina  %2d  %.4f  [%.4f, %.4f]   %.2e     %.2e (%d)   %.1e\n', rho, e.j, 100*e.r, 100*e.r_lo, 100*e.r_hi, ...
               sum(abs(W1 - W))/sum(W), sum(abs(W2 - W))/sum(W), usa, e.res_mercado);
        else
            pr(' %.2f  %s  (residuo %.1e, %d iteraciones)\n', rho, e.tipo, e.res_ley, e.iter);
        end
    end
end
fclose(salida);
