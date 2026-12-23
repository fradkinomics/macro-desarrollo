function [par, lam, ep, q, cfg] = cfg_base()
% CFG_BASE  Parametros y configuracion comunes (identicos a main_estacionario.m).
par.alpha = 0.456;  par.delta = 0.0364;  Ky = 1.809;
par.beta  = Ky/(par.alpha + Ky*(1 - par.delta));
lam = 1.144;
ep.s = [0.405 0.671 0.350 0.225 0.103 1 0.446 0.942 0.04731663];
ep.d = [1 3 2 3 1 3 3 3 2];
q = 9/36;
cfg.V = 48;  cfg.hcal = 2;  cfg.i2001 = 6;  cfg.blanco = 0.0573;  cfg.nbis = 25;
cfg.tol_ee = 1e-10;  cfg.maxit = 100000;  cfg.tol_acop = 1e-8;  cfg.ee_max = 0.00025;
cfg.H = 200;  cfg.Tac = 600;  cfg.M0 = 2000;
cfg.semilla_cal = 20261222;  cfg.semilla_acop = 1975;  cfg.semilla_fuera = 2001;
end
