function m = momentos_efectivos(z, g, P, alpha)
% MOMENTOS_EFECTIVOS  Momentos del proceso discretizado bajo su distribucion estacionaria g.
%   Persistencia efectiva: pendiente (= correlacion, porque la varianza estacionaria es la misma
%   en t y t+1) de log z' sobre log z. Desvio efectivo de las innovaciones: raiz de la varianza
%   condicional media, E_g[ Var(log z' | z) ]. Para la productividad medida A = z^alpha, ambos
%   desvios se multiplican por alpha (log A = alpha*log z), la persistencia no cambia.
lz = log(z(:));  mu = g'*lz;  v = g'*(lz - mu).^2;
Ez = P*lz;                                  % E[log z' | z_i]
Vz = P*(lz.^2) - Ez.^2;                     % Var[log z' | z_i]
cov1 = g'*((lz - mu).*(Ez - mu));
m.rho_ef = cov1/v;  m.sd_lz = sqrt(v);
m.sd_innov_z = sqrt(g'*Vz);  m.sd_innov_A = alpha*m.sd_innov_z;
end
