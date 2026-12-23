function [rho, kappa, cod] = rho_ratio(c1, c2, h1, h2)
% RHO_RATIO  Corrige por error de medicion con dos horizontes.
% Si corr_h = kappa * rho^h, entonces c2/c1 = rho^(h2-h1), asi que
% rho = (c2/c1)^(1/(h2-h1)) y kappa = c1 / rho^h1.
% cod = 0 ok; 1 si c1 <= 0 o c2 <= 0; 2 si c2/c1 >= 1 (rho >= 1). En 1 y 2 rho = NaN.
rho = NaN; kappa = NaN;
if ~(c1 > 0 && c2 > 0), cod = 1; return; end
q = c2 / c1;
if q >= 1, cod = 2; return; end
cod = 0;
rho   = q ^ (1 / (h2 - h1));
kappa = c1 / rho ^ h1;
end
