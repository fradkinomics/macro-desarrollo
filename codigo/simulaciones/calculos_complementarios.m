% CALCULOS_COMPLEMENTARIOS  Cifras deterministas del texto que no imprimen los otros scripts:
%   (a) TFP relativa a la eficiente si la riqueza no tuviera relacion con la productividad (W = g*K);
%   (b) proporcion anual de productores que deja de producir en el estado estacionario sin crisis,
%       para los valores de rho de la Tabla 3 (varianza de largo plazo de log z fija);
%   (c) cociente entre la productividad marginal y la media ponderada por capital, z_hat/z_bar;
%   (d) deuda sobre capital y f_i de la Tabla 2. No usa numeros aleatorios.
clear;
salida = fopen('salida_calculos_complementarios.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, ~, cfg, pz] = cfg_principal();
[z, g, P] = grilla_moll(pz.rho, pz.sig, pz.n, pz.mlo, pz.mhi);
[Wss, e] = ee_sin_crisis2(g, z, P, lam, par, cfg.tol_ee, cfg.maxit);
dg = describir_ee(g*sum(Wss), z, g, lam, par);
S = load('resultados_v3.mat', 'o', 'phi');
tfp_g = dg.tfp;  tfp_cr = e.tfp*(1 - S.o.perd_tfp);
pr('(a) TFP relativa a la eficiente: riqueza sin relacion con z %.4f; sin crisis %.4f; con crisis %.4f; parte del aporte del autofinanciamiento que deshacen las crisis %.3f\n', ...
   tfp_g, e.tfp, tfp_cr, (e.tfp - tfp_cr)/(e.tfp - tfp_g));
v0 = pz.sig^2/(1 - pz.rho^2);  rhos = [0.75 0.85 0.90 0.97];  x = zeros(1, 4);
for k = 1:4
    [zk, gk, Pk] = grilla_moll(rhos(k), sqrt(v0*(1 - rhos(k)^2)), pz.n, pz.mlo, pz.mhi);
    Wk = ee_sin_crisis2(gk, zk, Pk, lam, par, cfg.tol_ee, cfg.maxit);
    d = describir_ee(Wk, zk, gk, lam, par);  jm = pz.n - d.j + 1;            % tipo marginal, de menor a mayor
    u = zeros(pz.n, 1);  u(jm) = d.frac_marginal;  u(jm+1:end) = 1;
    x(k) = sum(gk.*u.*(Pk*(1 - u)))/sum(gk.*u);     % 1 - u: parte de cada tipo que no produce
    pr('(b) rho %.2f: produce %.1f%% de la poblacion; deja de producir %.2f%% de los productores por anio\n', rhos(k), 100*d.prod_pob, 100*x(k));
end
sig = [pz.sig 0.40];  coc = zeros(1, 2);
for k = 1:2
    [zk, gk, Pk] = grilla_moll(pz.rho, sig(k), pz.n, pz.mlo, pz.mhi);
    [Wk, ek] = ee_sin_crisis2(gk, zk, Pk, lam, par, cfg.tol_ee, cfg.maxit);  d = describir_ee(Wk, zk, gk, lam, par);
    coc(k) = zk(pz.n - d.j + 1)/(zk(end)*ek.tfp^(1/par.alpha));
    pr('(c) sigma %.4f: z_hat/z_bar = %.3f; tasa real %.3f%%\n', sig(k), coc(k), 100*ek.r);
end
fi = 1 - (1 - S.phi*ep.s).^(1./ep.d);
pr('(d) D/K = 1 - 1/lambda = %.4f; f_i en %%: %s\n', 1 - 1/lam, sprintf('%.2f ', 100*fi));
save('resultados_complementarios.mat', 'tfp_g', 'tfp_cr', 'rhos', 'x', 'coc', 'fi');
fclose(salida);
