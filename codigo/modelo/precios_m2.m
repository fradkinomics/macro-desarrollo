function [Y, Zeff, pi_t, r, esq] = precios_m2(W, z, lam, alpha, delta, r_esq)
% PRECIOS_M2  Igual que precios_m.m, con la seleccion de la tasa en la esquina explicitada.
%   Si el mercado de capital se vacia exactamente en el borde entre dos tipos (el tipo marginal
%   usa el 100% de su capacidad, con tolerancia 1e-10), cualquier r en
%   [pi*z_(j+1) - delta, pi*z_j - delta] es de equilibrio. precios_m.m elige siempre el extremo
%   superior. Aca, si se pasa r_esq y cae en ese intervalo, se usa r_esq (la tasa del estado
%   estacionario de esquina de ee_esquina.m); si no, el extremo superior, como antes. Fuera de la
%   esquina exacta el resultado es identico a precios_m.m. Solo para una economia (W n x 1).
[Y, Zeff, pi_t, r] = precios_m(W, z, lam, alpha, delta);
esq = false;
if nargin < 6 || isempty(r_esq), return; end
K = sum(W);  Wd = flipud(W);  zd = flipud(z);  cap = lam*cumsum(Wd);
j = find(cap >= K - 1e-12, 1);  capprev = [0; cap(1:end-1)];
frac = (K - capprev(j))/(lam*Wd(j));
if abs(frac - 1) < 1e-10 && j < numel(z)
    lo = pi_t*zd(j+1) - delta;  hi = pi_t*zd(j) - delta;
    if r_esq >= lo && r_esq <= hi, r = r_esq; esq = true; end
end
end
