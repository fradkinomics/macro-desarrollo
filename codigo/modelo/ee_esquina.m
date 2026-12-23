function [W, r, info] = ee_esquina(W0, z, P, lam, par, j, tol)
% EE_ESQUINA  Estado estacionario "de esquina": los j tipos mas productivos operan a plena
%   capacidad (k = lam*a), el tipo j+1 no opera, y el mercado de capital se vacia justo en
%   el borde entre los dos: lam*sum(W de los j tipos) = K. En ese borde la tasa no esta
%   determinada por un tipo indiferente: cualquier r en [pi*z_(j+1) - delta, pi*z_j - delta]
%   vacia el mercado (el tipo j quiere operar y esta restringido; el j+1 prefiere prestar).
%   precios.m elige siempre el extremo de arriba (r = pi*z_j - delta), y por eso la ley de
%   movimiento salta cuando el tipo marginal cambia. Aca r se trata como incognita dentro de
%   ese intervalo: para cada r se busca el W estacionario con esos j productores, y se elige r
%   por biseccion para que el mercado de capital se vacie (residuo e(r) = lam*sum_top W - K).
n = numel(z);  top = false(n,1);  top(n-j+1:n) = true;       % z esta ordenado de menor a mayor
e = @(r) residuo(r, W0, z, P, lam, par, top);
% intervalo de r compatible con el equilibrio: se evalua con pi del propio W(r)
lo = -par.delta + 1e-6;  hi = 0.2;
[elo] = e(lo);  [ehi] = e(hi);
if sign(elo) == sign(ehi), W = NaN; r = NaN; info.ok = false; return; end
for it = 1:200
    mid = (lo + hi)/2;  em = e(mid);
    if sign(em) == sign(elo), lo = mid; elo = em; else, hi = mid; end
    if hi - lo < 1e-15, break; end
end
r = (lo + hi)/2;  [~, W, pi_t] = e(r);
zj = z(n-j+1);  zj1 = z(n-j);
info.r_lo = pi_t*zj1 - par.delta;  info.r_hi = pi_t*zj - par.delta;
info.dentro = r >= info.r_lo && r <= info.r_hi;
% residuo respecto de la ley de movimiento con esa tasa (ahorro y transicion originales)
R = 1 + r + lam*top.*max(pi_t*z - r - par.delta, 0);
Wn = P'*(par.beta*R.*W);
info.res_ley = sum(abs(Wn - W))/sum(W);
info.res_mercado = abs(lam*sum(W(top)) - sum(W))/sum(W);
info.ok = info.dentro && info.res_ley < tol && info.res_mercado < tol;
info.pi = pi_t;
end

function [res, W, pi_t] = residuo(r, W0, z, P, lam, par, top)
% W estacionario cuando operan exactamente los tipos "top" a plena capacidad y la tasa es r.
W = W0;
for it = 1:200000
    kz  = sum(z(top).*lam.*W(top));                % capital efectivo z*k usado
    Y   = kz^par.alpha;  pi_t = par.alpha*Y/kz;
    R   = 1 + r + lam*top.*max(pi_t*z - r - par.delta, 0);
    Wn  = P'*(par.beta*R.*W);
    if sum(abs(Wn - W))/sum(W) < 1e-14, W = Wn; break; end
    W = Wn;
end
kz = sum(z(top).*lam.*W(top));  Y = kz^par.alpha;  pi_t = par.alpha*Y/kz;
res = lam*sum(W(top)) - sum(W);
end
