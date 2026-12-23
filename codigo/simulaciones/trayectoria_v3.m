% TRAYECTORIA_V3  Trayectoria 1970-2025 con las crisis en sus anios reales, especificacion
%   principal v3 (sigma = 0,40/alpha; parametros de cfg_principal.m; phi, quema y M de
%   resultados_v3.mat). Mismo procedimiento que trayectoria_estacionario.m (que se conserva):
%   M historias previas de B anios desde W*, despues la historia real; media y banda p5-p95.
%   Convencion: un anio de crisis t ya muestra su golpe (se aplica al final de t-1).
%   Unidades: el modelo se reporta como 100*log(TFP_t/TFP_ss) (diferencias logaritmicas) y, para
%   la comparacion con S-W, tambien como variacion porcentual 100*(TFP_t/TFP_1997 - 1).
%   Series de la PWT 11.0 (rtfpna, TFP a precios nacionales constantes, 2017 = 1), Argentina:
%   correlacion en NIVELES = modelo medio vs desvio de 100*log(rtfpna) respecto de su tendencia
%   HP (lambda = 100, anual); en VARIACIONES = diferencia anual del modelo medio vs diferencia
%   anual de 100*log(rtfpna) (sin filtrar).
clear; clc;
salida = fopen('salida_trayectoria_v3.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg, pz] = cfg_principal();
[z, g, P] = grilla_moll(pz.rho, pz.sig, pz.n, pz.mlo, pz.mhi);  N = numel(ep.s);  inicio = ep.anios_ini;
load('resultados_v3.mat', 'Wst', 'tfp_ss', 'B', 'M', 'phi');

% --- Redistribucion de cada anio y economia: B anios al azar + historia real ------------
anios = (1970:2025)';  na = numel(anios);  T = B + na;
rng(cfg.semilla_tray, 'twister');  U1 = rand(B, M);  U2 = rand(B, M);
F = zeros(T + 5, M);
for m = 1:M
    t = 1;
    while t <= B
        if U1(t,m) < q
            i = min(N, floor(U2(t,m)*N) + 1);  d = ep.d(i);
            F(t:t+d-1, m) = 1 - (1 - phi*ep.s(i))^(1/d);  t = t + d;
        else, t = t + 1; end
    end
end
F(B+1:end, :) = 0;
for i = 1:N
    t0 = B + find(anios == inicio(i)) - 1;
    F(t0:t0+ep.d(i)-1, :) = 1 - (1 - phi*ep.s(i))^(1/ep.d(i));
end
% --- Simulacion ---------------------------------------------------------------------
W = repmat(Wst, 1, M);  tf = zeros(T, M);
for t = 1:T
    [W, tf(t,:)] = paso_m(W, z, P, lam, par);
    W = (1 - F(t,:)).*W + F(t,:).*(g*sum(W, 1));
end
X = 100*log(tf(B+1:end,:)/tfp_ss);
tfpm = mean(X, 2);  banda = zeros(na, 2);
for j = 1:na, banda(j,:) = prctile_simple(X(j,:), [5 95]); end
pr('phi = %.6f; quema %d; %d historias previas\nAnio  media  p5  p95   (100*log(TFP/TFP_ss))\n', phi, B, M);
for j = 1:na, pr('%d  %7.2f  %7.2f  %7.2f\n', anios(j), tfpm(j), banda(j,1), banda(j,2)); end
sw = [0 -0.41 -0.24 -1.71 -3.49 -5.73];  j97 = find(anios == 1997);
pr('\n1997-2003 respecto de 1997 (modelo medio): anio | dif. log x100 | variacion %% | S-W (sobrevivientes, Tabla 3)\n');
for h = 0:6
    dl = tfpm(j97+h) - tfpm(j97);
    if h <= 5, pr(' %d | %6.2f | %6.2f | %6.2f\n', 1997+h, dl, 100*(exp(dl/100) - 1), sw(h+1));
    else, pr(' %d | %6.2f | %6.2f |   -\n', 1997+h, dl, 100*(exp(dl/100) - 1)); end
end
% --- PWT (solo Matlab: readtable) -----------------------------------------------------
correl = @(x, y) subsref(corrcoef(x(:), y(:)), struct('type', '()', 'subs', {{1, 2}}));   % corr() pide un toolbox
hay_pwt = exist('readtable') > 0 && exist(cfg.ruta_pwt, 'file') > 0;
if hay_pwt
    D = readtable(cfg.ruta_pwt, 'Sheet', 'Data');
    D = D(strcmp(D.countrycode, 'ARG') & D.year >= 1970, :);
    ap = D.year;  lt = 100*log(D.rtfpna);
    n = numel(lt);  e = ones(n,1);  D2 = spdiags([e -2*e e], 0:2, n-2, n);
    ciclo = lt - (speye(n) + 100*(D2'*D2))\lt;
    [~, ia, ib] = intersect(anios, ap);
    pr('\nPWT rtfpna, Argentina, %d-%d (%d anios en comun con el modelo)\n', min(ap), max(ap), numel(ia));
    pr('Correlacion en niveles (modelo medio vs ciclo HP lambda 100 de 100*log rtfpna): %.3f\n', correl(tfpm(ia), ciclo(ib)));
    pr('Correlacion en variaciones (diferencia anual del modelo medio vs diferencia anual de 100*log rtfpna): %.3f\n', correl(diff(tfpm(ia)), diff(lt(ib))));
end
% --- Figura ---------------------------------------------------------------------------
figure('visible', 'off');  hold on;
for i = 1:N
    x0 = inicio(i) - 0.5;  x1 = inicio(i) + ep.d(i) - 0.5;
    patch([x0 x1 x1 x0], [-30 -30 30 30], [0.88 0.88 0.88], 'EdgeColor', 'none');
end
plot(anios, banda(:,1), ':', 'Color', [0.4 0.4 0.4]);  plot(anios, banda(:,2), ':', 'Color', [0.4 0.4 0.4]);
h1 = plot(anios, tfpm, '-', 'Color', [0 0 0], 'LineWidth', 1.8);
lim = [min(banda(:,1)) - 1, max(banda(:,2)) + 1];  leyenda = {'Modelo: 100 log(TFP / TFP sin crisis) (media; punteado p5-p95)'};
hh = h1;
if hay_pwt
    h2 = plot(ap, ciclo, '--', 'Color', [0.84 0.37 0], 'LineWidth', 1.5);  hh = [h1 h2];
    leyenda{2} = 'PWT rtfpna: 100 log, desvio respecto de su tendencia HP (\lambda = 100)';  lim = [min([lim(1); ciclo - 1]), max([lim(2); ciclo + 1])];
end
ylim(lim);  xlim([1970 2025]);  box on;  xlabel('Anio');  ylabel('Diferencia logaritmica x 100');
legend(hh, leyenda, 'Location', 'southoutside');
title(sprintf('TFP: modelo (\\sigma = %.3f) con las crisis argentinas vs datos', pz.sig));
print('-dpng', 'trayectoria_v3.png');
fclose(salida);
