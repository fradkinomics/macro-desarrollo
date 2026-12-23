function d = describir_ee(W, z, g, lam, par)
% DESCRIBIR_EE  Momentos de una distribucion de riqueza por tipo W (n x 1) con precios de equilibrio.
%   prod_pob: masa de poblacion que produce (tipos por encima del marginal mas la fraccion del
%   marginal que opera); prod_riq: participacion en la riqueza de esos tipos (con el marginal
%   ponderado por la fraccion de su capacidad que usa); top10_riq: participacion en la riqueza del
%   10% mas talentoso de la poblacion (tipos de arriba cuya masa acumulada bajo g llega a 0,10;
%   top10_masa informa la masa exacta, porque la grilla es discreta).
[Y, Zeff, pi_t, r] = precios_m(W, z, lam, par.alpha, par.delta);
K = sum(W);  Wd = flipud(W);  gd = flipud(g);  cap = lam*cumsum(Wd);
j = find(cap >= K - 1e-12, 1);  capprev = [0; cap(1:end-1)];  frac = min(1, (K - capprev(j))/(lam*Wd(j)));
d.K = K;  d.Y = Y;  d.tfp = (Zeff/z(end))^par.alpha;  d.KY = K/Y;  d.r = r;  d.pi = pi_t;
d.j = j;  d.frac_marginal = frac;
d.prod_pob = sum(gd(1:j-1)) + frac*gd(j);
d.prod_riq = (sum(Wd(1:j-1)) + frac*Wd(j))/K;
m = cumsum(gd) <= 0.10 + 1e-12;  d.top10_masa = sum(gd(m));  d.top10_riq = sum(Wd(m))/K;
d.mascara_top10 = flipud(m);
d.mascara_prod = flipud([true(j-1,1); false(numel(z)-j+1,1)]);   % tipos que producen a pleno en el EE
end
