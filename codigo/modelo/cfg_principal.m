function [par, lam, ep, q, cfg, pz] = cfg_principal()
% CFG_PRINCIPAL  UNICA fuente de parametros de la especificacion principal desde el 22/12
%   (version 3). Todos los scripts *_v3.m la usan, asi que cambiar sigma, rho o la grilla
%   en un solo lugar actualiza todo. Cambio respecto de la version 2: sigma = 0,40/alpha
%   (decision del autor: correspondencia entre z del modelo y la productividad medida A = z^alpha).
par.alpha = 0.456;  par.delta = 0.0364;  Ky = 1.809;
par.beta  = Ky/(par.alpha + Ky*(1 - par.delta));
lam = 1.144;
pz.rho = 0.90;  pz.sig = 0.40/par.alpha;  pz.n = 80;  pz.mlo = 6;  pz.mhi = 1.645;
%       1975  1980-82 1987-88 1989-91 1995  2001-03 2013-15 2018-20 2022-23
ep.s = [0.405 0.671   0.350   0.225   0.103 1       0.446   0.942   0.04731663];
ep.d = [1     3       2       3       1     3       3       3       2];
ep.anios_ini = [1975 1980 1987 1989 1995 2001 2013 2018 2022];
q = numel(ep.s)/(48 - (sum(ep.d) - numel(ep.s)));       % 9/36 = 0,25
cfg.V = 48;  cfg.hcal = 2;  cfg.i2001 = 6;  cfg.blanco = 0.0573;  cfg.nbis = 25;
cfg.tol_ee = 1e-10;  cfg.maxit = 100000;  cfg.tol_acop = 1e-8;  cfg.ee_max = 0.00025;
cfg.H = 200;  cfg.Tac = 600;  cfg.M0 = 2000;
cfg.semilla_cal = 20261222;  cfg.semilla_acop = 1975;  cfg.semilla_fuera = 2001;
cfg.semilla_quema = 20261223;  cfg.semilla_tray = 19702025;
cfg.ruta_pwt = fullfile(ruta_datos('originales'), 'pwt', 'pwt110.xlsx');
end
