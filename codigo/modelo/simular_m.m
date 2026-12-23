function out = simular_m(W0, z, g, P, lam, par, ep, q, phi, U1, U2)
% SIMULAR_M  Simula M economias independientes en paralelo durante T anios.
%   W0: n x 1 (todas parten del mismo W) o n x M. U1, U2: T x M uniformes que deciden,
%   en cada anio y economia, si empieza una crisis (U1 < q, solo si no hay una en curso)
%   y cual de los 9 episodios es (U2). El episodio i redistribuye en total phi*s(i),
%   repartido en partes iguales (en tasa) entre sus d(i) anios, igual que simular_rep2.m.
%   Orden dentro del anio t: precios y TFP con la riqueza de comienzo de t, ahorro,
%   y al final del anio la redistribucion de la crisis si corresponde.
[T, M] = size(U1);  n = numel(z);  N = numel(ep.s);
W = repmat(W0, 1, M/size(W0,2));
ocup = zeros(1, M);  fr = zeros(1, M);
out.tfp = zeros(T, M);  out.y = zeros(T, M);  out.r = zeros(T, M);  out.ini = zeros(T, M);  out.cri = false(T, M);
for t = 1:T
    [W, out.tfp(t,:), out.y(t,:), out.r(t,:)] = paso_m(W, z, P, lam, par);
    emp = (ocup == 0) & (U1(t,:) < q);              % economias donde empieza un episodio
    if any(emp)
        i = min(N, floor(U2(t,emp)*N) + 1);
        out.ini(t, emp) = i;
        ocup(emp) = ep.d(i);
        fr(emp) = 1 - exp(log(1 - min(phi*ep.s(i), 0.999999))./ep.d(i));
    end
    act = ocup > 0;  out.cri(t,:) = act;        % anio con golpe de crisis
    if any(act)
        W(:,act) = (1 - fr(act)).*W(:,act) + fr(act).*(g*sum(W(:,act), 1));
        ocup(act) = ocup(act) - 1;
    end
end
end
