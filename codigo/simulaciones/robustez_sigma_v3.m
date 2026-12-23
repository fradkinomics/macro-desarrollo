% ROBUSTEZ_SIGMA_V3  Robustez a sigma respecto del nuevo principal (sigma = 0,40/alpha).
%   Los resultados con phi recalibrado de sigma = 0,40, 0,56 y 0,8772 siguen valiendo
%   (robustez_sigma_v2.m: el procedimiento completo no depende del phi principal salvo por la fila
%   de phi fijo y el phi con que arranca el primer acoplamiento). Aca solo se agrega la fila de phi
%   fijo en el phi principal NUEVO, con la misma quema, el mismo M y los mismos sorteos que cada
%   sigma uso en robustez_sigma_v2.m. Se reporta tambien el desvio efectivo de las innovaciones.
clear; clc;
salida = fopen('salida_robustez_sigma_v3.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg, pz] = cfg_principal();
S = load('resultados_robustez_sigma_v2.mat', 'RS', 'sigs');  phi0 = S.RS{3}.phi;
pr('phi principal (sigma %.4f) = %.6f\n', pz.sig, phi0);
pr(' sigma  | desvio innov. log A (efectivo / teorico) | quema  M   | phi recal. / TFP (e.e.) / Y / r con crisis | phi fijo %.4f: caida / TFP (e.e.) / Y / r\n', phi0);
F = cell(3,1);
for k = 1:3
    sig = S.sigs(k);  R = S.RS{k};
    [z, g, P] = grilla_moll(pz.rho, sig, pz.n, pz.mlo, pz.mhi);  me = momentos_efectivos(z, g, P, par.alpha);
    [Wst, e] = ee_sin_crisis2(g, z, P, lam, par, cfg.tol_ee, cfg.maxit);
    rng(cfg.semilla_cal, 'twister');  U1 = rand(R.B+cfg.V+cfg.hcal, R.M);  U2 = rand(R.B+cfg.V+cfg.hcal, R.M);
    F{k} = estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, phi0, U1, U2), R.B, cfg.V, e.tfp, e.y, cfg.i2001, cfg.hcal);
    f = F{k};  o = R.o;
    pr(' %.4f | %.4f / %.4f | %4d %5d | %.6f / %.3f (%.3f) / %.3f / %.3f | %.3f / %.3f (%.3f) / %.3f / %.3f\n', sig, ...
       par.alpha*me.sd_lz*sqrt(1 - me.rho_ef^2), par.alpha*sig, R.B, R.M, R.phi, 100*o.perd_tfp, 100*o.ee_tfp, 100*o.perd_y, 100*o.r_media, ...
       100*f.caida, 100*f.perd_tfp, 100*f.ee_tfp, 100*f.perd_y, 100*f.r_media);
end
save('resultados_robustez_sigma_v3.mat', 'F', 'phi0');
fclose(salida);
