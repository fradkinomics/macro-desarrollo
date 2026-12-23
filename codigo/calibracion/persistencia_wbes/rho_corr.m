function c = rho_corr(a, b, w)
% RHO_CORR  Correlacion de Pearson de a y b, ponderada por w (w = unos: la usual).
% c = cov_w(a,b) / sqrt(var_w(a) var_w(b)), con medias ponderadas.
if nargin < 3 || isempty(w), w = ones(size(a)); end
a = a(:); b = b(:); w = w(:) / sum(w);
ma = sum(w .* a);  mb = sum(w .* b);
c = sum(w .* (a - ma) .* (b - mb)) / sqrt(sum(w .* (a - ma).^2) * sum(w .* (b - mb).^2));
end
