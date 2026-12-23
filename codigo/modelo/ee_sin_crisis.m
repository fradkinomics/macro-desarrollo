function [W, it, tfp, Y, r] = ee_sin_crisis(W0, z, P, lam, par, tol, maxit)
% EE_SIN_CRISIS  Estado estacionario deterministico: punto fijo W* = F(W*).
%   Itera la ley de movimiento hasta que ||W(t+1) - W(t)||_1 / ||W(t)||_1 < tol.
W = W0;
for it = 1:maxit
    Wn = paso_m(W, z, P, lam, par);
    if sum(abs(Wn - W))/sum(W) < tol, W = Wn; break; end
    W = Wn;
end
if it == maxit, warning('ee_sin_crisis: no convergio en %d iteraciones', maxit); end
[~, tfp, Y, r] = paso_m(W, z, P, lam, par);
end
