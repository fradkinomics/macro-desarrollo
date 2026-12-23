function q = rho_percentil(v, p)
% RHO_PERCENTIL  Percentil p (en %) de v sin NaN, por interpolacion lineal
% entre estadisticos de orden (misma regla que prctile de Matlab:
% el dato ordenado i corresponde al percentil 100*(i-0.5)/n).
% Se escribe aparte porque prctile es del Statistics Toolbox.
v = sort(v(~isnan(v)));  n = numel(v);
if n == 0, q = NaN; return; end
pos = n * p / 100 + 0.5;
pos = min(max(pos, 1), n);
lo = floor(pos);  hi = ceil(pos);
q = v(lo) + (pos - lo) * (v(hi) - v(lo));
end
