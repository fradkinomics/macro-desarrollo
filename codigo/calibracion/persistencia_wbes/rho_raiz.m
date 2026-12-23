function r = rho_raiz(c, h)
% RHO_RAIZ  rho_h = c^(1/h). Si c <= 0 no hay raiz real positiva: devuelve NaN.
r = NaN(size(c));
ok = c > 0;
r(ok) = c(ok) .^ (1 ./ h);
end
