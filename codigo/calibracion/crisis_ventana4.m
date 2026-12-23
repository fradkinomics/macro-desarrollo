%% crisis_ventana4.m  Crisis argentinas 1970-2024 con ventana cambiaria de 4 anios
% Que hace:
%   1a) fecha crisis cambiarias con el criterio de Laeven-Valencia (LV) sobre el
%       tipo de cambio oficial de fin de periodo del FMI, con ventanas de 3, 4 y
%       5 anios, y valida contra LV 1970-2017;
%   1b) arma episodios 1970-2024 con la ventana de 4 anios (reglas A y B);
%   1c) compara el crecimiento del PIB PWT (rgdpna) contra el PIB INDEC en
%       2005-2023 (todos los anios comunes);
%   1d) calcula la perdida de producto (LV variante C y contra nivel previo) de
%       la crisis de 2022 y su tamanio relativo a 2001; guarda s2022_4 y s2022_3.
% Se corre con run_all.m. Sin toolboxes. Probado en MATLAB R2021a.
% Salidas: salida_crisis_ventana4.txt y crisis_ventana4.mat
clear; clc;
dD   = ruta_datos('originales');
fout = fopen('salida_crisis_ventana4.txt', 'w');
P    = @(varargin) imprimir(fout, varargin{:});   % imprime en pantalla y en el archivo

%% 0. Filtro HP sin toolbox (igual que crisis_extendidas.m)
% Por que: (I + lambda D'D) tau = y es la condicion de primer orden del filtro HP.
hp = @(x, l) (speye(numel(x)) + l * (diff(speye(numel(x)), 2)' * diff(speye(numel(x)), 2))) \ x(:);

%% 1a. Fechado cambiario con FMI fin de periodo y ventanas de 3, 4 y 5 anios
% Por que: LV (2012, nota 8) usan el tipo de cambio oficial de fin de periodo y
% la regla 30%/10pp: crisis en t si dep(t) >= 30% y dep(t)-dep(t-1) >= 10 pp.
% Ventana de w anios: tras fechar t, los anios t+1..t+w-1 no abren otra crisis.
% Resultado esperado: con w = 5 se reproduce LV (1975, 1981, 1987, 2002, 2013).
Fe = leer_fmi(fullfile(dD, 'fmi', 'ER_ARG_XDC_USD_EOP_RT_A.csv'));
Fe = sortrows(Fe, 'TIME_PERIOD');
anio_f = Fe.TIME_PERIOD;  fin_f = Fe.OBS_VALUE;
dep_f = [NaN; 100 * (fin_f(2:end) ./ fin_f(1:end-1) - 1)];
d1 = [NaN; dep_f(1:end-1)];
c0 = dep_f >= 30 & (dep_f - d1) >= 10;  c0(isnan(dep_f) | isnan(d1)) = false;
lv_cc = [1975 1981 1987 2002 2013];
s = anio_f >= 1971 & anio_f <= 2024;
P('=== 1a. CRISIS CAMBIARIAS, FMI FIN DE PERIODO, CRITERIO LV 30%%/10pp, 1971-2024 ===\n');
P('Datos FMI: %d-%d\n', anio_f(1), anio_f(end));
P('Sin ventana (anios que cumplen el criterio): %s\n', num2str(anio_f(s & c0)'));
fechado = struct();
for w = 3:5
    cw = ventana(anio_f, c0, w);
    fechado.(sprintf('w%d', w)) = anio_f(s & cw)';
    f17 = anio_f(anio_f >= 1971 & anio_f <= 2017 & cw)';
    ok = isequal(f17, lv_cc);
    P('Ventana %d anios: %s | 1971-2017: %s -> %s\n', w, num2str(anio_f(s & cw)'), num2str(f17), ...
      ternario(ok, 'REPRODUCE EXACTAMENTE A LV', 'NO reproduce a LV'));
end
P('\nDetalle 1970-2024 (dep en %%, d_dep en pp, C = cumple sin ventana):\n%6s %14s %9s %9s %3s\n', 'anio', 'e fin', 'dep', 'd_dep', 'C');
for k = find(anio_f >= 1970 & anio_f <= 2024)'
    P('%6d %14.6g %9.1f %9.1f %3s\n', anio_f(k), fin_f(k), dep_f(k), dep_f(k) - d1(k), ternario(c0(k), 'X', '.'));
end

%% 1b. Episodios 1970-2024 con ventana de 4 anios
% Por que: un episodio es un bloque de anios consecutivos.
%   Regla A: anios con algun INICIO fechado (cambiaria con ventana 4, bancaria LV, deuda).
%   Regla B: anios en que se cumple el criterio de alguna crisis (cambiaria sin
%   ventana, bancaria, deuda); un bloque cuenta solo si contiene un inicio fechado.
% Bancarias LV: 1980, 1989, 1995, 2001. Deuda: 1982, 1989, 2001, 2014, 2019, 2020.
banc = [1980 1989 1995 2001];  deud = [1982 1989 2001 2014 2019 2020];
camb4 = fechado.w4;  camb4 = camb4(camb4 >= 1970 & camb4 <= 2024);
camb0 = anio_f(anio_f >= 1970 & anio_f <= 2024 & c0)';
iniA = unique([camb4 banc deud]);
critB = unique([camb0 banc deud]);
P('\n=== 1b. EPISODIOS 1970-2024 (ventana cambiaria de 4 anios) ===\n');
P('Cambiarias fechadas (w=4): %s; cambiarias sin ventana: %s\n', num2str(camb4), num2str(camb0));
P('Bancarias: %s; Deuda: %s\n', num2str(banc), num2str(deud));
[epA, durA] = bloques(iniA, iniA);
[epB, durB] = bloques(critB, iniA);
esperA = [1975 1975; 1980 1982; 1987 1987; 1989 1989; 1995 1995; 2001 2002; 2013 2014; 2018 2020; 2022 2022];
esperB = [1975 1975; 1980 1982; 1987 1989; 1995 1995; 2001 2002; 2013 2015; 2018 2020; 2022 2023];
reportar(P, 'A (inicios fechados)', epA, durA, esperA, camb4, camb0, banc, deud);
reportar(P, 'B (anios consecutivos que cumplen algun criterio)', epB, durB, esperB, camb4, camb0, banc, deud);

%% 1c. PIB: PWT rgdpna vs INDEC (millones de $ de 2004), 2005-2023
% Por que: antes de encadenar INDEC sobre PWT hay que ver si miden lo mismo en
% la ventana comun. Anual INDEC = suma de los cuatro trimestres (fila 7 del cuadro 1).
Tp  = readtable(fullfile(dD, 'pwt', 'pwt110.xlsx'), 'Sheet', 'Data');
arg = strcmp(Tp.countrycode, 'ARG');
anio_p = Tp.year(arg);  rgdpna = Tp.rgdpna(arg);
Ci  = readcell(fullfile(dD, 'indec', 'sh_oferta_demanda_09_26.xls'), 'Sheet', 'cuadro 1');
fila_anio = Ci(4,:);  fila_trim = Ci(5,:);  fila_pib = Ci(7,:);
trim_i = [];  anio_col = NaN;
for j = 1:size(Ci,2)
    a = fila_anio{j};
    if ischar(a) || isstring(a), a = sscanf(char(a), '%d', 1); end
    if isnumeric(a) && ~isempty(a) && ~isnan(a), anio_col = a; end
    t = fila_trim{j};
    if (ischar(t) || isstring(t)) && isnumeric(fila_pib{j}) && ~isnan(fila_pib{j}) && ~strcmpi(strtrim(char(t)), 'Total')
        trim_i(end+1,:) = [anio_col, sscanf(char(t), '%d', 1), fila_pib{j}]; %#ok<SAGROW>
    end
end
anio_i = unique(trim_i(:,1));  pib_i = nan(size(anio_i));
for k = 1:numel(anio_i)
    q = trim_i(:,1) == anio_i(k);
    if sum(q) == 4, pib_i(k) = sum(trim_i(q,3)); end   % solo anios completos
end
P('\n=== 1c. CRECIMIENTO DEL PIB: PWT 11.0 rgdpna vs INDEC (suma de trimestres, $ de 2004) ===\n');
P('%6s %9s %9s %9s\n', 'anio', 'PWT', 'INDEC', 'dif (pp)');
an = (2005:2023)';  gp = nan(size(an));  gi = gp;
for k = 1:numel(an)
    a = an(k);
    gp(k) = 100 * (rgdpna(anio_p == a) / rgdpna(anio_p == a-1) - 1);
    gi(k) = 100 * (pib_i(anio_i == a) / pib_i(anio_i == a-1) - 1);
    P('%6d %9.2f %9.2f %9.2f\n', a, gp(k), gi(k), gp(k) - gi(k));
end
[mx, imx] = max(abs(gp - gi));
P('Diferencia media absoluta: %.2f pp; maxima: %.2f pp (%d)\n', mean(abs(gp - gi)), mx, an(imx));
P('Crecimiento acumulado 2004-2023: PWT %.2f%%, INDEC %.2f%%\n', ...
  100 * (rgdpna(anio_p == 2023) / rgdpna(anio_p == 2004) - 1), 100 * (pib_i(anio_i == 2023) / pib_i(anio_i == 2004) - 1));
P('INDEC anuales completos: %s\n', num2str(anio_i(~isnan(pib_i))'));

%% 1d. Perdida de la crisis de 2022 (variante C y contra nivel previo)
% Por que: mismo metodo que crisis_extendidas.m: HP lambda=100 en [T-20,T-1],
% tendencia extrapolada desde tau(T-1) con g = (tau(T-1)-tau(T-20))/19, y
% b(t) = 100*(tendencia(t) - log Y(t)). Y = PWT hasta 2023, encadenado con el
% crecimiento INDEC en 2024 y 2025. Resultado esperado: 2001 = 71,1.
anio = [anio_p; (2024:2025)'];  Y = [rgdpna; NaN(2,1)];
for a = 2024:2025
    Y(anio == a) = Y(anio == a-1) * pib_i(anio_i == a) / pib_i(anio_i == a-1);
end
y = log(Y);
P('\n=== 1d. PERDIDA DE PRODUCTO, T = 2022 (y control T = 2001) ===\n');
P('Serie: PWT hasta 2023; 2024 y 2025 con crecimiento INDEC (%.2f%%, %.2f%%)\n', ...
  100*(Y(anio==2024)/Y(anio==2023)-1), 100*(Y(anio==2025)/Y(anio==2024)-1));
P('%6s %7s | %7s %7s %7s %7s | %8s %8s | %8s %8s\n', 'T', 'g(%)', 'b(T)', 'b(T+1)', 'b(T+2)', 'b(T+3)', ...
  'C[T,T+3]', 'C[T,T+2]', 'N[T,T+3]', 'N[T,T+2]');
res = zeros(2,4);  TT = [2001 2022];
for i = 1:2
    T = TT(i);
    w = anio >= T-20 & anio <= T-1;
    tau = hp(y(w), 100);
    g = (tau(end) - tau(1)) / (numel(tau) - 1);
    tend = tau(end) + g * (1:4)';
    yo = y(anio >= T & anio <= T+3);
    b = 100 * (tend - yo)';
    cN = 100 * max(0, y(anio == T-1) - yo)';
    res(i,:) = [sum(b) sum(b(1:3)) sum(cN) sum(cN(1:3))];
    P('%6d %7.2f | %7.2f %7.2f %7.2f %7.2f | %8.1f %8.1f | %8.1f %8.1f\n', T, 100*g, b, res(i,:));
    if i == 2, P('  contra nivel previo, por anio: %s\n', sprintf('%.2f ', cN)); end
end
L01 = res(1,1);
P('Perdida C de 2001 = %.1f (esperado 71,1)\n', L01);
s2022_4 = res(2,1) / L01;  s2022_3 = res(2,2) / L01;
if s2022_4 < 0, P('AVISO: suma [T,T+3] negativa (%.1f): s2022_4 se pone en 0\n', res(2,1)); s2022_4 = 0; end
if s2022_3 < 0, P('AVISO: suma [T,T+2] negativa (%.1f): s2022_3 se pone en 0\n', res(2,2)); s2022_3 = 0; end
P('s2022_4 = %.1f/%.1f = %.3f;  s2022_3 = %.1f/%.1f = %.3f\n', res(2,1), L01, s2022_4, res(2,2), L01, s2022_3);
P('Contra nivel previo (referencia, no se guarda): 2022 [T,T+3] = %.1f, [T,T+2] = %.1f; 2001 = %.1f\n', ...
  res(2,3), res(2,4), res(1,3));
fclose(fout);
save('crisis_ventana4.mat', 's2022_4', 's2022_3', 'epA', 'durA', 'epB', 'durB', 'res');

%% Funciones auxiliares
function imprimir(fid, varargin)
fprintf(varargin{:});  fprintf(fid, varargin{:});
end

function cw = ventana(anio, c0, w)
% Tras fechar una crisis en t, los anios t+1..t+w-1 no abren otra.
cw = false(size(c0));  ult = -Inf;
for k = 1:numel(c0)
    if c0(k) && anio(k) - ult >= w, cw(k) = true; ult = anio(k); end
end
end

function [ep, dur] = bloques(a, ini)
% Bloques de anios consecutivos de a; se conservan los que contienen un inicio.
a = unique(a);  cortes = [0 find(diff(a) > 1) numel(a)];  ep = zeros(0,2);
for e = 1:numel(cortes)-1
    bl = a(cortes(e)+1:cortes(e+1));
    if any(ismember(bl, ini)), ep(end+1,:) = [bl(1) bl(end)]; end %#ok<AGROW>
end
dur = ep(:,2) - ep(:,1) + 1;
end

function reportar(P, nom, ep, dur, esper, camb4, camb0, banc, deud)
P('\nRegla %s:\n%12s %9s   %s\n', nom, 'episodio', 'duracion', 'anios (C=cambiaria fechada, c=cumple cambiario sin fechar, B=bancaria, D=deuda)');
for e = 1:size(ep,1)
    t = '';
    for a = ep(e,1):ep(e,2)
        et = sprintf('%d:', a);
        if any(camb4 == a), et = [et 'C']; elseif any(camb0 == a), et = [et 'c']; end
        if any(banc == a), et = [et 'B']; end
        if any(deud == a), et = [et 'D']; end
        t = [t ' ' et]; %#ok<AGROW>
    end
    P('%7d-%4d %9d   %s\n', ep(e,1), ep(e,2), dur(e), t);
end
P('N = %d episodios; suma de duraciones = %d anios (de 55 en 1970-2024)\n', size(ep,1), sum(dur));
if isequal(ep, esper), P('Coincide con lo esperado.\n'); else, P('DIFIERE de lo esperado.\n'); end
end

function T = leer_fmi(f)
o = detectImportOptions(f, 'Delimiter', ',', 'NumHeaderLines', 0);
o.VariableNamesLine = 1;  o.DataLines = [2 Inf];
o = setvartype(o, {'TIME_PERIOD', 'OBS_VALUE'}, 'double');
T = readtable(f, o);  T = T(:, {'TIME_PERIOD', 'OBS_VALUE'});
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end
