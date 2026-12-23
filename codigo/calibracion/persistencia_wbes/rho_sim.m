function [x0, xh] = rho_sim(N, rho, kappa, h, eta)
% RHO_SIM  Simula N firmas con talento de proceso BKS y lo mide con ruido.
% Proceso BKS (Buera, Kaboski y Shin): cada periodo la firma conserva su z con
% probabilidad rho y con probabilidad 1-rho saca un z nuevo de la Pareto(eta).
% log z de una Pareto con cola eta es exponencial con tasa eta, y como el z nuevo
% sale de la misma distribucion, corr(log z_t, log z_{t+h}) = rho^h exacto.
% Medicion: x = log z + e, con e ~ N(0, s2) independiente en cada ronda y
% s2 = var(log z)(1-kappa)/kappa, asi que var(log z)/var(x) = kappa y
% corr(x_t, x_{t+h}) = kappa * rho^h.
% h puede ser un vector (un horizonte por firma).
if isscalar(h), h = h * ones(N,1); end
lz = -log(rand(N,1)) / eta;
l0 = lz;
for t = 1:max(h)
  cambia = (rand(N,1) > rho) & (t <= h);
  lz(cambia) = -log(rand(sum(cambia),1)) / eta;
end
s_e = sqrt((1/eta^2) * (1 - kappa) / kappa);
x0 = l0 + s_e * randn(N,1);
xh = lz + s_e * randn(N,1);
end
