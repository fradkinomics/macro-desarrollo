function out = simular_m3(W0, z, g, P, lam, par, ep, q, phi, U1, U2, mascaras)
% SIMULAR_M3  simular_m.m mas el registro, en cada anio y economia, de la participacion en la
%   riqueza de los grupos de tipos definidos en MASCARAS (n x G logico), medida con la riqueza
%   de comienzo de anio (la que determina precios y TFP). Las trayectorias de TFP, Y, r, inicios
%   y anios de crisis son identicas a las de simular_m.m con los mismos sorteos.
[T, M] = size(U1);  N = numel(ep.s);  G = size(mascaras, 2);
W = repmat(W0, 1, M/size(W0,2));
ocup = zeros(1, M);  fr = zeros(1, M);
out.tfp = zeros(T, M);  out.y = zeros(T, M);  out.r = zeros(T, M);  out.ini = zeros(T, M);  out.cri = false(T, M);
out.part = zeros(T, M, G);
for t = 1:T
    K = sum(W, 1);
    for k = 1:G, out.part(t,:,k) = sum(W(mascaras(:,k),:), 1)./K; end
    [W, out.tfp(t,:), out.y(t,:), out.r(t,:)] = paso_m(W, z, P, lam, par);
    emp = (ocup == 0) & (U1(t,:) < q);
    if any(emp)
        i = min(N, floor(U2(t,emp)*N) + 1);
        out.ini(t, emp) = i;  ocup(emp) = ep.d(i);
        fr(emp) = 1 - exp(log(1 - min(phi*ep.s(i), 0.999999))./ep.d(i));
    end
    act = ocup > 0;  out.cri(t,:) = act;
    if any(act)
        W(:,act) = (1 - fr(act)).*W(:,act) + fr(act).*(g*sum(W(:,act), 1));
        ocup(act) = ocup(act) - 1;
    end
end
end
