function Q = rho_par(P, r1, r2)
% RHO_PAR  Une las firmas que estan (validas y no recortadas) en las rondas r1 y r2
% por panelid. Devuelve x de cada ronda, horizonte h = fy2 - fy1, peso wmedian
% del primer anio y sector a 2 digitos en cada ronda.
i1 = find(P.keep & P.ronda == r1);
i2 = find(P.keep & P.ronda == r2);
if numel(unique(P.panelid(i1))) ~= numel(i1) || numel(unique(P.panelid(i2))) ~= numel(i2)
  error('panelid repetido dentro de una ronda');
end
[~, a, b] = intersect(P.panelid(i1), P.panelid(i2));
j1 = i1(a);  j2 = i2(b);
Q.panelid = P.panelid(j1);
Q.x1 = P.xd(j1);  Q.x2 = P.xd(j2);
Q.h  = P.fy(j2) - P.fy(j1);
Q.w1 = P.w(j1);
Q.sec1 = P.sec(j1);  Q.sec2 = P.sec(j2);
Q.a4b1 = P.sec_de_a4b(j1);  Q.a4b2 = P.sec_de_a4b(j2);
Q.N = numel(j1);
end
