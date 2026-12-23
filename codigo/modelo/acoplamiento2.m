function [B, res] = acoplamiento2(W0s, Wref, z, g, P, lam, par, ep, q, phi, U1, U2, tol)
% ACOPLAMIENTO2  Igual que acoplamiento.m, pero la quema se define con el ULTIMO anio en que la
%   distancia supera tol (mas uno), no con el primero en que cae debajo: si la distancia vuelve a
%   subir (puede pasar cuando dos economias muy cercanas quedan de lados distintos de un salto del
%   tipo marginal), la quema la cubre. Reporta tambien la distancia maxima despues del primer cruce.
% ACOPLAMIENTO  Test de acoplamiento: economias que parten de condiciones iniciales
%   distintas (columnas de W0s) y la economia de referencia (Wref) reciben LA MISMA
%   secuencia de crisis. Para cada historia h (columna de U1, U2) y condicion inicial c
%   se registra el primer anio en que ||W_c - W_ref||_1/||W_ref||_1 < tol. La quema B es
%   el maximo sobre todas las historias y condiciones. Tambien se verifica que, una vez
%   por debajo de tol, la distancia no vuelva a superarla.
[T, H] = size(U1);  C = size(W0s, 2);
res.anio = zeros(H, C);  res.ult = zeros(H, C);  res.dmax_post = zeros(H, C);  res.vuelve = false(H, C);  res.dist_fin = zeros(H, C);
for h = 1:H
    % las C+1 economias de esta historia se simulan juntas, con la misma columna de sorteos
    Wall = [Wref, W0s];
    Wt = zeros(T, numel(z), C+1);
    ocup = 0;  fr = 0;
    for t = 1:T
        Wall = paso_m(Wall, z, P, lam, par);
        if ocup == 0 && U1(t,h) < q
            i = min(numel(ep.s), floor(U2(t,h)*numel(ep.s)) + 1);
            ocup = ep.d(i);  fr = 1 - exp(log(1 - min(phi*ep.s(i), 0.999999))/ep.d(i));
        end
        if ocup > 0
            Wall = (1 - fr)*Wall + fr*(g*sum(Wall, 1));  ocup = ocup - 1;
        end
        Wt(t,:,:) = reshape(Wall, [1, size(Wall)]);
    end
    ref = Wt(:,:,1);
    for c = 1:C
        d = sum(abs(Wt(:,:,c+1) - ref), 2)./sum(ref, 2);
        k = find(d < tol, 1, 'first');
        if isempty(k), res.anio(h,c) = Inf; else
            res.anio(h,c) = k;  res.vuelve(h,c) = any(d(k:end) >= tol);
            u = find(d >= tol, 1, 'last');  if isempty(u), u = 0; end;  res.ult(h,c) = u + 1;  res.dmax_post(h,c) = max(d(k:end)); end
        res.dist_fin(h,c) = d(end);
    end
end
if any(isinf(res.anio(:))), B = Inf; else, B = max(res.ult(:)); end
end
