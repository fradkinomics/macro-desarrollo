function [W, info] = ee_sin_crisis2(W0, z, P, lam, par, tol, maxit)
% EE_SIN_CRISIS2  Estado estacionario sin crisis, contemplando el caso de esquina.
%   1) Itera la ley de movimiento original (ee_sin_crisis.m). Si ||W(t+1)-W(t)||_1/||W(t)||_1
%      < tol, el estado es "interior": el tipo marginal opera en parte y fija r = pi*z_j - delta.
%   2) Si no converge, la iteracion queda en un ciclo: el tipo marginal llega a plena capacidad,
%      salta al siguiente y la tasa salta pi*(z_j - z_(j+1)). Se busca entonces el estado de
%      esquina (ee_esquina.m): los j tipos de arriba operan a plena capacidad, el mercado se
%      vacia en el borde y r queda dentro del intervalo [pi*z_(j+1) - delta, pi*z_j - delta].
%      Se prueban los j que aparecen en el ciclo y sus vecinos; se acepta el que tiene r dentro
%      del intervalo y residuos de la ley de movimiento y del mercado de capital < tol.
%   info.tipo: 'interior', 'esquina' o 'sin solucion'. info.res_ley: residuo final respecto de
%   la ley de movimiento (con la tasa de equilibrio que corresponde).
W = W0;  info.tipo = 'sin solucion';  info.iter = maxit;
for it = 1:maxit
    Wn = paso_m(W, z, P, lam, par);
    d = sum(abs(Wn - W))/sum(W);
    W = Wn;
    if d < tol, info.tipo = 'interior'; info.iter = it; info.res_ley = d; break; end
end
[Y, Zeff, pi_t, r] = precios_m(W, z, lam, par.alpha, par.delta);
if ~strcmp(info.tipo, 'interior')
    % tipos marginales visitados en el ciclo (contados desde arriba)
    js = zeros(60,1);  Wc = W;
    for t = 1:60
        K = sum(Wc);  cap = lam*cumsum(flipud(Wc));  js(t) = find(cap >= K - 1e-12, 1);
        Wc = paso_m(Wc, z, P, lam, par);
    end
    cand = unique([js; js - 1; js + 1]);  cand = cand(cand >= 1 & cand < numel(z));
    for k = 1:numel(cand)
        [We, re, ie] = ee_esquina(W, z, P, lam, par, cand(k), tol);
        if ie.ok
            W = We;  r = re;  info.tipo = 'esquina';  info.j = cand(k);
            info.r_lo = ie.r_lo;  info.r_hi = ie.r_hi;  info.res_ley = ie.res_ley;
            info.res_mercado = ie.res_mercado;  info.ciclo_j = unique(js)';
            n = numel(z);  top = false(n,1);  top(n-cand(k)+1:n) = true;
            kz = sum(z(top).*lam.*W(top));  Y = kz^par.alpha;  Zeff = kz/sum(W);
            break
        end
    end
end
info.tfp = (Zeff/z(end))^par.alpha;  info.y = Y;  info.r = r;  info.K = sum(W);
end
