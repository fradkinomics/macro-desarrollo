function [Wn, tfp, Y, r] = paso_m(W, z, P, lam, par)
% PASO_M  Un anio sin redistribucion: precios, ahorro beta*R*a y transicion de z.
%   Devuelve la TFP relativa a la eficiente, (Zeff/z_max)^alpha, de cada economia.
[Y, Zeff, pi_t, r] = precios_m(W, z, lam, par.alpha, par.delta);
tfp = (Zeff/z(end)).^par.alpha;
R   = 1 + r + lam*max(pi_t.*z - r - par.delta, 0);  % n x M
Wn  = P'*(par.beta*R.*W);
end
