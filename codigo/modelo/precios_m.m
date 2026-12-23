function [Y, Zeff, pi_t, r] = precios_m(W, z, lam, alpha, delta)
% PRECIOS_M  Equilibrio estatico de un anio para M economias a la vez.
%   W es n x M: columna m = riqueza de cada tipo z (de menor a mayor) en la economia m.
%   Misma logica que precios.m: los mas productivos operan con k = lam*a hasta agotar
%   el capital K; el tipo marginal opera solo con lo que queda. Aca eso se escribe como
%   k_eff = min(lam*a, capital que todavia queda), que no necesita un bucle.
K       = sum(W, 1);                                % 1 x M
Wd      = flipud(W);  zd = flipud(z);               % de mayor a menor productividad
cap     = lam*cumsum(Wd, 1);                        % capital que pueden usar los tipos 1..j
capprev = [zeros(1, size(W,2)); cap(1:end-1, :)];   % capital usado por los tipos mas productivos
keff    = min(lam*Wd, max(K - capprev, 0));
Zeff    = sum(zd.*keff, 1)./K;
Y       = (Zeff.*K).^alpha;                         % L = 1
pi_t    = alpha*Y./(Zeff.*K);                       % ganancia por unidad de z*k
j       = sum(capprev < K - 1e-12, 1);              % tipo marginal (indice en zd)
r       = pi_t.*zd(j)' - delta;                     % el marginal esta indiferente
end
