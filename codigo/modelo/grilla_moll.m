function [z, g, P, lz] = grilla_moll(rho, sig_e, n, mlo, mhi)
% GRILLA_MOLL  AR(1) de log z en una grilla equiespaciada entre -mlo y +mhi desvios
%   estacionarios, con la cola superior cortada como en Moll (2014, Apendice E1):
%   barrera en el percentil 95 de la estacionaria (mhi = 1,645) y sin corte
%   practico abajo (mlo grande). Como Moll usa una barrera reflectante, cuya
%   estacionaria es la lognormal truncada y reescalada (nota 57), aca la masa que
%   saldria de la grilla se reparte proporcionalmente en cada fila (no se apila en
%   el borde, que es lo que haria Tauchen).
sd = sig_e/sqrt(1-rho^2);
lz = linspace(-mlo*sd, mhi*sd, n)';  h = lz(2)-lz(1);
F = @(x) 0.5*erfc(-x/sqrt(2));
P = zeros(n);
for i=1:n
  mu = rho*lz(i);
  up = [lz(1:end-1)+h/2; Inf];  lo = [-Inf; lz(2:end)-h/2];
  up(end) = lz(end)+h/2;                       % corta arriba en el borde de la grilla
  P(i,:) = (F((up-mu)/sig_e) - F((lo-mu)/sig_e))';
  P(i,:) = P(i,:)/sum(P(i,:));                 % reescala: barrera reflectante
end
z = exp(lz);
g = ones(n,1)/n;
for it=1:500000, g2=P'*g; if max(abs(g2-g))<1e-15, g=g2; break; end; g=g2; end
g = g/sum(g);
end
