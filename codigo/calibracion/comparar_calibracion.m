% COMPARAR_CALIBRACION  Compara lo que sale de los datos con los valores cargados en cfg_principal.m
%   (Tabla 1: alpha, delta, K/Y, beta, lambda, q; Tabla 2: perdidas, s_i, d_i). Los parametros del modelo se
%   cargaron redondeados; aca se controla que cada redondeo corresponda al dato. Escribe
%   salida_comparar_calibracion.txt.
clear;
[par, lam, ep, q] = cfg_principal();
A = load('calib_perimetro.mat');  B = load('calib_delta.mat');  L = load('calib_lambda.mat');
X = load('crisis_extendidas.mat');  V = load('crisis_ventana4.mat');
Ky = par.beta*par.alpha/(1 - par.beta*(1 - par.delta));
nom = {'alpha', 'delta', 'K/Y del sector empresario', 'K/Y sobre valor agregado total', 'lambda'};
dat = [A.alpha_emp, B.delta, A.Ky2, L.Ky_emp_media, A.lambda_techo2];
usa = [par.alpha, par.delta, Ky, 1.598, lam];  tol = [5e-4 5e-5 5e-4 5e-4 5e-4];
fid = fopen('salida_comparar_calibracion.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(fid, varargin{:})];
ok = true;
pr('%-34s %12s %12s\n', 'Parametro', 'datos', 'modelo');
for k = 1:numel(dat)
    b = abs(dat(k) - usa(k)) <= tol(k) + 1e-12;  ok = ok && b;
    if b, m = 'OK'; else, m = 'DIFIERE'; end
    pr('%-34s %12.6f %12.6f  %s\n', nom{k}, dat(k), usa(k), m);
end
pr('beta (de alpha, delta y K/Y)        %.6f\n', par.beta);
% Tamanios: variante C (brecha logaritmica) relativa a 2001. En 1995 el PIB no cayo debajo de la
% tendencia y se usa la perdida contra el anio previo, relativa a la de 2001 medida igual. El ultimo
% episodio empieza en 2022 (ventana cambiaria de cuatro anios) y sale de crisis_ventana4.m.
T = [1975 1980 1987 1989 1995 2001 2013 2018];  i01 = X.T0 == 2001;
s = zeros(1, 9);  perd = zeros(1, 9);
for k = 1:8
    i = X.T0 == T(k);
    if T(k) == 1995, perd(k) = X.LN(i);  s(k) = X.LN(i)/X.LN(i01); else, perd(k) = X.LC4(i);  s(k) = X.LC4(i)/X.LC4(i01); end
end
perd(9) = V.res(2,1);  s(9) = V.s2022_4;
pr('\nEpisodio  perdida   s (datos)  s (modelo)  d\n');
for k = 1:9
    b = abs(s(k) - ep.s(k)) < 1.5e-3;  ok = ok && b;
    if b, m = 'OK'; else, m = 'DIFIERE'; end
    pr('%d     %7.1f   %9.4f  %9.4f  %d  %s\n', ep.anios_ini(k), perd(k), s(k), ep.s(k), ep.d(k), m);
end
pr('\nq = 9/(48 - %d) = %.4f\n', sum(ep.d) - 9, q);
if ok, pr('CALIBRACION EXTERNA: coincide con cfg_principal.m\n'); else, pr('CALIBRACION EXTERNA: HAY DIFERENCIAS\n'); end
fclose(fid);
