% BKS_V3  Robustez BKS respecto del nuevo principal. El resultado con phi recalibrado de BKS sigue
%   valiendo (bks_estacionario.m); se agrega la fila de phi fijo en el phi principal nuevo, con la
%   misma quema, el mismo M y los mismos sorteos, y la persistencia efectiva del proceso de BKS.
clear; clc;
salida = fopen('salida_bks_v3.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg, pz] = cfg_principal();
S = load('resultados_robustez_sigma_v2.mat', 'RS');  phi0 = S.RS{3}.phi;
X = load('resultados_bks_estacionario.mat', 'R');  R = X.R;
rho = 0.90;  eta = 4.84;  nb = 40;  qmax = 0.999;
[z, g] = grilla_pareto(eta, nb, qmax);  P = rho*eye(nb) + (1 - rho)*ones(nb,1)*g';
me = momentos_efectivos(z, g, P, par.alpha);
[Wst, e] = ee_sin_crisis2(g, z, P, lam, par, cfg.tol_ee, cfg.maxit);
rng(cfg.semilla_cal, 'twister');  U1 = rand(R.B+cfg.V+cfg.hcal, R.M);  U2 = rand(R.B+cfg.V+cfg.hcal, R.M);
f = estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, phi0, U1, U2), R.B, cfg.V, e.tfp, e.y, cfg.i2001, cfg.hcal);
o = R.o;  u = R.fuera;
pr('BKS (rho %.2f, eta %.2f, %d tipos, qmax %.3f). Persistencia efectiva de log z: %.4f; desvio de las innovaciones de log A: %.4f\n', rho, eta, nb, qmax, me.rho_ef, par.alpha*me.sd_lz*sqrt(1 - me.rho_ef^2));
pr('   EE sin crisis: %s; TFP %.4f; r %.3f%%; quema %d; M %d\n', e.tipo, e.tfp, 100*e.r, R.B, R.M);
pr('   phi recalibrado %.6f (bks_estacionario.m): caida %.3f%%, TFP %.3f%% (e.e. %.3f), Y %.3f%% (e.e. %.3f), r %.3f%%; semilla indep. TFP %.3f%%, Y %.3f%%\n', ...
   R.phi, 100*o.caida, 100*o.perd_tfp, 100*o.ee_tfp, 100*o.perd_y, 100*o.ee_y, 100*o.r_media, 100*u.perd_tfp, 100*u.perd_y);
pr('   phi fijo en el principal nuevo %.6f: caida %.3f%%, TFP %.3f%% (e.e. %.3f), Y %.3f%% (e.e. %.3f), r %.3f%%\n', ...
   phi0, 100*f.caida, 100*f.perd_tfp, 100*f.ee_tfp, 100*f.perd_y, 100*f.ee_y, 100*f.r_media);
save('resultados_bks_v3.mat', 'f', 'phi0', 'me');
fclose(salida);
