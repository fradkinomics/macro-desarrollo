function R = rho_bootstrap(Q1, Q2, B, ponderar)
% RHO_BOOTSTRAP  Remuestrea firmas con reposicion dentro de cada par por separado
% y recalcula corr_P1, corr_P2, h medio de P2, rho_ratio y kappa en cada replica.
% Usa rand (no randi) para que funcione con la semilla "legacy" rand('seed',.).
R.c1 = zeros(B,1); R.c2 = zeros(B,1); R.h2 = zeros(B,1);
R.rho = NaN(B,1);  R.kappa = NaN(B,1); R.cod = zeros(B,1);
N1 = Q1.N;  N2 = Q2.N;
for b = 1:B
  i1 = floor(rand(N1,1) * N1) + 1;
  i2 = floor(rand(N2,1) * N2) + 1;
  if ponderar, w1 = Q1.w1(i1); w2 = Q2.w1(i2); else, w1 = []; w2 = []; end
  R.c1(b) = rho_corr(Q1.x1(i1), Q1.x2(i1), w1);
  R.c2(b) = rho_corr(Q2.x1(i2), Q2.x2(i2), w2);
  R.h2(b) = mean(Q2.h(i2));
  [R.rho(b), R.kappa(b), R.cod(b)] = rho_ratio(R.c1(b), R.c2(b), 4, R.h2(b));
end
end
