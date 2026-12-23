function o = ciclo_historico(W0, z, g, P, lam, par, ep, phi, tol, anios_ini)
% CICLO_HISTORICO  Equilibrio periodico: la secuencia historica de crisis 1975-2023 se
%   repite indefinidamente. Se busca el punto fijo del mapa de un ciclo, W* = G(W*),
%   iterando vueltas hasta que ||W_fin - W_ini||_1/||W_ini||_1 < tol.
L = 2023 - 1975 + 1;  f = zeros(L, 1);
for i = 1:numel(anios_ini)
    k = anios_ini(i) - 1975 + 1;
    f(k:k+ep.d(i)-1) = 1 - exp(log(1 - min(phi*ep.s(i), 0.999999))/ep.d(i));
end
W = W0;
for vuelta = 1:1000
    Wini = W;  tfp = zeros(L,1);  y = zeros(L,1);
    for t = 1:L
        [W, tfp(t), y(t)] = paso_m(W, z, P, lam, par);
        if f(t) > 0, W = (1 - f(t))*W + f(t)*g*sum(W); end
    end
    if sum(abs(W - Wini))/sum(Wini) < tol, break; end
end
o.vueltas = vuelta;  o.tfp = tfp;  o.y = y;
o.caida2001 = 1 - tfp(2003-1975+1)/tfp(2001-1975+1);
end
