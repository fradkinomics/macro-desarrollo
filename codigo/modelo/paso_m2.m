function [Wn, tfp, Y, r, esq] = paso_m2(W, z, P, lam, par, r_esq)
% PASO_M2  Un anio sin crisis con la seleccion de precios de precios_m2.m (una economia).
if nargin < 6, r_esq = []; end
[Y, Zeff, pi_t, r, esq] = precios_m2(W, z, lam, par.alpha, par.delta, r_esq);
tfp = (Zeff/z(end))^par.alpha;
R   = 1 + r + lam*max(pi_t*z - r - par.delta, 0);
Wn  = P'*(par.beta*R.*W);
end
