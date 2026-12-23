%% crisis_extendidas.m  Crisis argentinas 1970-2025: fechado cambiario, PIB 2024-2026, perdidas y duraciones
% Que hace:
%   1) aplica el criterio de crisis cambiaria de Laeven-Valencia (LV) con cuatro
%      series de tipo de cambio: promedio anual PWT 11.0 (xr), promedio anual
%      BCRA Com. A 3500, fin de anio BCRA Com. A 3500 y fin de periodo oficial
%      del FMI (dataset ER, la fuente de LV); con y sin la regla de
%      "ventana de 5 anios" de LV (2012, nota 8);
%   2) extiende el PIB real PWT (rgdpna, hasta 2023) con el crecimiento del PIB
%      INDEC a precios de 2004 (2024, 2025 y 2026 provisorio = primer semestre);
%   3) calcula la perdida de producto LV variante C (brecha en logs) de los 9
%      episodios (7 previos + 2018 + 2023);
%   4) calcula la alternativa sin tendencia (perdida contra el nivel de T-1) y
%      copia del Excel de LV 2020 las medidas de magnitud de las 4 crisis
%      bancarias argentinas;
%   5) arma episodios como bloques de anios consecutivos de crisis y reporta su
%      duracion.
% Se corre con run_all.m. Sin toolboxes. Salida: salida_crisis_extendidas.txt
% Requiere MATLAB (readtable/readcell leen .xls/.xlsx); probado en R2021a.
clear; clc;
dD   = ruta_datos('originales');
fout = fopen('salida_crisis_extendidas.txt', 'w');
P    = @(varargin) imprimir(fout, varargin{:});   % imprime en pantalla y en el archivo

%% 0. Filtro HP sin toolbox
% Por que: la tendencia tau minimiza sum (y-tau)^2 + lambda*sum(Delta^2 tau)^2;
% la condicion de primer orden es (I + lambda D'D) tau = y, con D la matriz de
% segundas diferencias. Es la misma funcion que en tamanio_crisis.m.
hp = @(x, l) (speye(numel(x)) + l * (diff(speye(numel(x)), 2)' * diff(speye(numel(x)), 2))) \ x(:);

%% 1a. Tipo de cambio PWT 11.0 (xr) para Argentina
% Por que: xr es el tipo de cambio nominal promedio anual (moneda local por
% dolar) de la PWT. Se lee de pwt110.xlsx (hoja Data). Los valores estan en
% pesos actuales (por eso 1950-1991 son numeros minusculos): para tasas de
% variacion la unidad no importa. Resultado esperado: 74 obs. 1950-2023.
Tp  = readtable(fullfile(dD, 'pwt', 'pwt110.xlsx'), 'Sheet', 'Data');
arg = strcmp(Tp.countrycode, 'ARG');
anio_p = Tp.year(arg);  xr = Tp.xr(arg);  rgdpna = Tp.rgdpna(arg);
P('=== 1. TIPO DE CAMBIO Y CRITERIO CAMBIARIO DE LAEVEN-VALENCIA ===\n');
P('PWT 11.0, variable xr (promedio anual, moneda local por USD), ARG: %d obs, %d-%d, faltantes: %d\n', ...
  numel(xr), anio_p(1), anio_p(end), sum(isnan(xr)));

%% 1b. Tipo de cambio de referencia BCRA Com. A 3500 (diario)
% Por que: es el mayorista oficial desde el 4/3/2002. Promedio anual = media de
% los datos diarios del anio; fin de anio = ultimo dato de diciembre. 2002 es
% parcial (marzo-diciembre: enero-febrero no tienen A 3500) y 2026 llega hasta
% el ultimo dato del archivo. Resultado esperado: ~6000 datos diarios.
% Las fechas se leen como numero de serie de Excel con readmatrix desde la
% celda C5 (columna C = fecha, D = pesos por dolar), sin pasar por Excel: asi
% no dependen del idioma de Windows (con Excel en castellano algunas fechas
% llegan como texto 'abr', 'dic' y no se reconocen).
M = readmatrix(fullfile(dD, 'bcra', 'com3500.xls'), 'Sheet', 1, 'UseExcel', false, 'Range', 'C5');
M = M(all(~isnan(M(:,1:2)), 2), 1:2);
fecha = datetime(M(:,1), 'ConvertFrom', 'excel');  tc = M(:,2);
P('BCRA A 3500: %d datos diarios, %s a %s\n', numel(tc), datestr(fecha(1), 'dd/mm/yyyy'), datestr(fecha(end), 'dd/mm/yyyy'));
anio_b = (2002:year(fecha(end)))';
prom_b = nan(size(anio_b));  fin_b = prom_b;  nobs_b = prom_b;  ult_b = cell(size(anio_b));
for k = 1:numel(anio_b)
    s = year(fecha) == anio_b(k);
    prom_b(k) = mean(tc(s));  nobs_b(k) = sum(s);
    d = s & month(fecha) == 12;
    if any(d)
        idx = find(d, 1, 'last');  fin_b(k) = tc(idx);  ult_b{k} = datestr(fecha(idx), 'dd/mm/yyyy');
    else
        ult_b{k} = 'sin dic';
    end
end

%% 1b'. Tipo de cambio oficial de fin de periodo del FMI (dataset ER)
% Por que: LV (2012, nota 8) calculan la depreciacion con el tipo de cambio
% oficial de FIN DE PERIODO del FMI (WEO/IFS). El dataset ER del FMI es la
% version actual de esa serie (IFS). Se baja tambien el promedio del periodo
% (PA_RT) para confirmar que es el mismo dato que la xr de la PWT.
% Resultado esperado: 1950-2025, pesos actuales por dolar.
% (la primera fila del CSV son los nombres; las celdas de texto largo
% confunden la deteccion automatica, por eso se fijan las opciones a mano)
Fe = leer_fmi(fullfile(dD, 'fmi', 'ER_ARG_XDC_USD_EOP_RT_A.csv'));
Fa = leer_fmi(fullfile(dD, 'fmi', 'ER_ARG_XDC_USD_PA_RT_A.csv'));
Fe = sortrows(Fe, 'TIME_PERIOD');  Fa = sortrows(Fa, 'TIME_PERIOD');
anio_f = Fe.TIME_PERIOD;  fin_f = Fe.OBS_VALUE;
[comun, ia, ib] = intersect(Fa.TIME_PERIOD, anio_p);
P('FMI ER fin de periodo (EOP_RT): %d obs, %d-%d\n', numel(fin_f), anio_f(1), anio_f(end));
dif = Fa.OBS_VALUE(ia) ./ xr(ib) - 1;
P('FMI ER promedio (PA_RT) vs PWT xr, %d-%d: coinciden (|dif| < 0,5%%) en %d de %d anios; difieren en: %s\n', ...
  comun(1), comun(end), sum(abs(dif) < 0.005), numel(dif), num2str(comun(abs(dif) >= 0.005)'));

%% 1c. Depreciaciones y criterio LV
% Por que: LV definen crisis cambiaria en t si (i) dep(t) >= 30% y
% (ii) dep(t) - dep(t-1) >= 10 p.p., con dep(t) = 100*(e(t)/e(t-1) - 1) y e en
% pesos por dolar. LV 2012 (WP/12/163, nota 8) usan el tipo de cambio oficial
% de FIN DE PERIODO del WEO y agregan: si el criterio se cumple varios anios
% seguidos, se toma el primer anio de cada ventana de 5 anios. Se aplican dos
% lecturas de esa regla: V1 = tras fechar una crisis en t, ningun anio de
% t+1..t+4 abre otra (ventana desde la crisis fechada); V2 = la ventana se
% aplica solo a rachas de anios consecutivos que cumplen.
% Para dep(2002) con BCRA se usa como e(2001) el valor de convertibilidad de
% la PWT (xr 2001 = 0,9995) y como dep(2001) el 0% de la PWT, porque la A 3500
% empieza en 2002.
dep_p = [NaN; 100 * (xr(2:end) ./ xr(1:end-1) - 1)];
e01 = xr(anio_p == 2001);
dep_bp = 100 * ([prom_b(1); prom_b(2:end)] ./ [e01; prom_b(1:end-1)] - 1);
dep_bf = 100 * ([fin_b(1);  fin_b(2:end)]  ./ [e01; fin_b(1:end-1)]  - 1);
dep_f = [NaN; 100 * (fin_f(2:end) ./ fin_f(1:end-1) - 1)];
d01 = dep_p(anio_p == 2001);
[cr_p0, cr_p1, cr_p2]    = criterio_lv(anio_p, dep_p, NaN);
[cr_bp0, cr_bp1, cr_bp2] = criterio_lv(anio_b, dep_bp, d01);
[cr_bf0, cr_bf1, cr_bf2] = criterio_lv(anio_b, dep_bf, d01);
[cr_f0, cr_f1, cr_f2]    = criterio_lv(anio_f, dep_f, NaN);

P('\nTabla 1a. PWT xr (promedio anual), 1970-2023. dep en %%; d_dep = dep(t)-dep(t-1) en p.p.\n');
P('  C = cumple 30%%/10pp; V1 = con ventana de 5 anios desde la crisis fechada; V2 = ventana solo en rachas\n');
P('%6s %14s %10s %10s %3s %3s %3s\n', 'anio', 'xr', 'dep', 'd_dep', 'C', 'V1', 'V2');
for k = find(anio_p >= 1970)'
    P('%6d %14.6g %10.1f %10.1f %3s %3s %3s\n', anio_p(k), xr(k), dep_p(k), dep_p(k) - dep_p(max(k-1,1)), ...
      marca(cr_p0(k)), marca(cr_p1(k)), marca(cr_p2(k)));
end
P('\nTabla 1a''. FMI ER, fin de periodo oficial (la serie de LV), 1970-2025\n');
P('%6s %14s %10s %10s %3s %3s %3s\n', 'anio', 'e fin', 'dep', 'd_dep', 'C', 'V1', 'V2');
for k = find(anio_f >= 1970)'
    P('%6d %14.6g %10.1f %10.1f %3s %3s %3s\n', anio_f(k), fin_f(k), dep_f(k), dep_f(k) - dep_f(max(k-1,1)), ...
      marca(cr_f0(k)), marca(cr_f1(k)), marca(cr_f2(k)));
end
P('\nTabla 1b. BCRA Com. A 3500: promedio anual y fin de anio (ultimo dato de diciembre)\n');
P('%6s %5s %10s %11s %9s %9s %3s %3s %3s | %10s %9s %9s %3s %3s %3s\n', 'anio', 'n', 'promedio', 'fin (fecha)', ...
  'dep_prom', 'd_dep', 'C', 'V1', 'V2', 'fin', 'dep_fin', 'd_dep', 'C', 'V1', 'V2');
for k = 1:numel(anio_b)
    if k == 1, dd1 = dep_bp(k) - d01; dd2 = dep_bf(k) - d01; else, dd1 = dep_bp(k) - dep_bp(k-1); dd2 = dep_bf(k) - dep_bf(k-1); end
    P('%6d %5d %10.4f %11s %9.1f %9.1f %3s %3s %3s | %10.4f %9.1f %9.1f %3s %3s %3s\n', anio_b(k), nobs_b(k), ...
      prom_b(k), ult_b{k}, dep_bp(k), dd1, marca(cr_bp0(k)), marca(cr_bp1(k)), marca(cr_bp2(k)), ...
      fin_b(k), dep_bf(k), dd2, marca(cr_bf0(k)), marca(cr_bf1(k)), marca(cr_bf2(k)));
end
P('Notas: 2002 BCRA es parcial (desde 4/3/2002) y usa e(2001) = 0,9995 y dep(2001) = 0 (PWT).\n');
P('2026 es parcial (hasta el ultimo dato del archivo); se muestra pero no entra en el fechado.\n');

% Resumen de anios que califican y validacion contra LV (1975, 1981, 1987, 2002, 2013)
lv_cc = [1975 1981 1987 2002 2013];
P('\nAnios que califican (C = sin ventana; V1, V2 = con ventana de 5 anios):\n');
rango = @(a, lo, hi) a >= lo & a <= hi;
s = rango(anio_p, 1971, 2023);  P('  PWT promedio 1971-2023  C: %s\n                         V1: %s\n                         V2: %s\n', ...
  num2str(anio_p(s & cr_p0)'), num2str(anio_p(s & cr_p1)'), num2str(anio_p(s & cr_p2)'));
s = rango(anio_b, 2003, 2025);  P('  BCRA promedio 2003-2025 C: %s\n                         V1: %s\n                         V2: %s\n', ...
  num2str(anio_b(s & cr_bp0)'), num2str(anio_b(s & cr_bp1)'), num2str(anio_b(s & cr_bp2)'));
P('  BCRA fin de anio 2003-2025 C: %s\n                         V1: %s\n                         V2: %s\n', ...
  num2str(anio_b(s & cr_bf0)'), num2str(anio_b(s & cr_bf1)'), num2str(anio_b(s & cr_bf2)'));
P('  (BCRA con 2002 incluido: promedio C=%s, fin C=%s)\n', marca(cr_bp0(1)), marca(cr_bf0(1)));
s = rango(anio_f, 1971, 2025);  P('  FMI fin de periodo 1971-2025 C: %s\n                         V1: %s\n                         V2: %s\n', ...
  num2str(anio_f(s & cr_f0)'), num2str(anio_f(s & cr_f1)'), num2str(anio_f(s & cr_f2)'));
P('\nValidacion contra LV (crisis cambiarias 1975, 1981, 1987, 2002, 2013; ninguna otra hasta 2017):\n');
validar(P, 'PWT promedio, C ', anio_p(rango(anio_p,1971,2017) & cr_p0), lv_cc, 1971, 2017);
validar(P, 'PWT promedio, V1', anio_p(rango(anio_p,1971,2017) & cr_p1), lv_cc, 1971, 2017);
validar(P, 'PWT promedio, V2', anio_p(rango(anio_p,1971,2017) & cr_p2), lv_cc, 1971, 2017);
validar(P, 'FMI fin,     C  ', anio_f(rango(anio_f,1971,2017) & cr_f0), lv_cc, 1971, 2017);
validar(P, 'FMI fin,     V1 ', anio_f(rango(anio_f,1971,2017) & cr_f1), lv_cc, 1971, 2017);
validar(P, 'FMI fin,     V2 ', anio_f(rango(anio_f,1971,2017) & cr_f2), lv_cc, 1971, 2017);
validar(P, 'BCRA prom.,  C  ', anio_b(rango(anio_b,2002,2017) & cr_bp0), lv_cc, 2002, 2017);
validar(P, 'BCRA prom.,  V1 ', anio_b(rango(anio_b,2002,2017) & cr_bp1), lv_cc, 2002, 2017);
validar(P, 'BCRA prom.,  V2 ', anio_b(rango(anio_b,2002,2017) & cr_bp2), lv_cc, 2002, 2017);
validar(P, 'BCRA fin,    C  ', anio_b(rango(anio_b,2002,2017) & cr_bf0), lv_cc, 2002, 2017);
validar(P, 'BCRA fin,    V1 ', anio_b(rango(anio_b,2002,2017) & cr_bf1), lv_cc, 2002, 2017);
validar(P, 'BCRA fin,    V2 ', anio_b(rango(anio_b,2002,2017) & cr_bf2), lv_cc, 2002, 2017);

%% 2. PIB real: PWT hasta 2023, INDEC desde 2024
% Por que: la PWT termina en 2023. El INDEC (Informe de avance, cuadro 1,
% millones de pesos de 2004) tiene 2004-2025 completo y 2026 hasta el 2do
% trimestre. Se encadena: Y(t) = Y(t-1)*[PIB_INDEC(t)/PIB_INDEC(t-1)] para
% t >= 2024. 2026 es provisorio: crecimiento del primer semestre 2026 contra
% el primer semestre 2025. Resultado esperado: crecimiento INDEC 2024 ~ -1,3%
% y 2025 ~ +4,5%; PWT e INDEC parecidos en 2017-2023.
Ci  = readcell(fullfile(dD, 'indec', 'sh_oferta_demanda_09_26.xls'), 'Sheet', 'cuadro 1');
fila_anio = Ci(4,:);  fila_trim = Ci(5,:);  fila_pib = Ci(7,:);
anio_i = [];  pib_i = [];  trim_i = [];          % trim_i: anio, trimestre, valor
anio_col = NaN;
for j = 1:size(Ci,2)
    a = fila_anio{j};
    if ischar(a) || isstring(a), a = sscanf(char(a), '%d', 1); end
    if isnumeric(a) && ~isempty(a) && ~isnan(a), anio_col = a; end
    t = fila_trim{j};
    if (ischar(t) || isstring(t)) && isnumeric(fila_pib{j}) && ~isnan(fila_pib{j})
        if strcmpi(strtrim(char(t)), 'Total')
            anio_i(end+1,1) = anio_col;  pib_i(end+1,1) = fila_pib{j}; %#ok<SAGROW>
        else
            trim_i(end+1,:) = [anio_col, sscanf(char(t), '%d', 1), fila_pib{j}]; %#ok<SAGROW>
        end
    end
end
P('\n=== 2. PIB REAL: PWT 11.0 (rgdpna) HASTA 2023 Y CRECIMIENTO INDEC DESDE 2024 ===\n');
P('INDEC cuadro 1 (millones de $ de 2004): anuales completos %d-%d; trimestres de %d: %d\n', ...
  anio_i(1), anio_i(end), max(trim_i(:,1)), sum(trim_i(:,1) == max(trim_i(:,1))));
h1 = @(a) sum(trim_i(trim_i(:,1) == a & trim_i(:,2) <= 2, 3));
g26 = h1(2026) / h1(2025) - 1;
P('2026: solo 1er y 2do trimestre. Crecimiento 1er semestre 2026 vs 1er semestre 2025 = %.2f%% (se usa como provisorio anual)\n', 100*g26);
P('\nComparacion de crecimientos 2017-2023 (%%):\n%6s %10s %10s %10s\n', 'anio', 'PWT', 'INDEC', 'dif');
for a = 2017:2023
    gp = 100 * (rgdpna(anio_p == a) / rgdpna(anio_p == a-1) - 1);
    gi = 100 * (pib_i(anio_i == a) / pib_i(anio_i == a-1) - 1);
    P('%6d %10.2f %10.2f %10.2f\n', a, gp, gi, gp - gi);
end
gp_acum = 100 * (rgdpna(anio_p == 2023) / rgdpna(anio_p == 2016) - 1);
gi_acum = 100 * (pib_i(anio_i == 2023) / pib_i(anio_i == 2016) - 1);
P('Acumulado 2016-2023: PWT %.2f%%, INDEC %.2f%%\n', gp_acum, gi_acum);
anio = [anio_p; (2024:2026)'];
Y = [rgdpna; NaN(3,1)];
for a = 2024:2025
    Y(anio == a) = Y(anio == a-1) * pib_i(anio_i == a) / pib_i(anio_i == a-1);
end
Y(anio == 2026) = Y(anio == 2025) * (1 + g26);
P('\nSerie encadenada (mill. US$ 2021 de la PWT):\n');
for a = 2022:2026
    P('%6d %12.1f  crecimiento %6.2f%%%s\n', a, Y(anio == a), 100*(Y(anio == a)/Y(anio == a-1) - 1), ...
      ternario(a >= 2024, '  (INDEC)', ''));
end
P('  2026 = provisorio (primer semestre).\n');
y = log(Y);

%% 3. Perdida de producto, LV variante C (brecha en logs), 9 episodios
% Por que: mismo metodo que tamanio_crisis.m (columna "Perd C"): HP lambda=100
% sobre log PIB en [T-20,T-1]; la tendencia se extrapola desde tau(T-1) con su
% crecimiento medio en la ventana, g = (tau(T-1)-tau(T-20))/19; perdida =
% sum_{t=T}^{T+3} 100*(tendencia(t) - log PIB(t)). Resultado esperado para los
% 7 previos: 28,8; 47,7; 24,9; 16,0; -44,8; 71,1; 31,7.
T0  = [1975 1980 1987 1989 1995 2001 2013 2018 2023];
ref = [28.8 47.7 24.9 16.0 -44.8 71.1 31.7 NaN NaN];
lam = 100;  n = numel(T0);
LC4 = zeros(n,1);  LC3 = LC4;  gT = LC4;  b = nan(n,4);  LN = LC4;  bN = nan(n,4);
for i = 1:n
    T = T0(i);
    w = anio >= T-20 & anio <= T-1;
    tau = hp(y(w), lam);
    gT(i) = (tau(end) - tau(1)) / (numel(tau) - 1);
    tend = tau(end) + gT(i) * (1:4)';
    yo = y(anio >= T & anio <= T+3);
    b(i,:) = 100 * (tend - yo)';
    LC4(i) = sum(b(i,:));  LC3(i) = sum(b(i,1:3));
    % 4a. Alternativa sin tendencia: caida contra el nivel de T-1, solo si es caida
    bN(i,:) = 100 * max(0, y(anio == T-1) - yo)';
    LN(i) = sum(bN(i,:));
end
P('\n=== 3. PERDIDA DE PRODUCTO, LV VARIANTE C (brecha en logs, en %% del PIB de tendencia, sumada) ===\n');
P('%6s %7s | %7s %7s %7s %7s | %8s %8s %8s\n', 'T', 'g(%)', 'b(T)', 'b(T+1)', 'b(T+2)', 'b(T+3)', '[T,T+3]', '[T,T+2]', 'previo');
for i = 1:n
    P('%6d %7.2f | %7.2f %7.2f %7.2f %7.2f | %8.1f %8.1f %8s\n', T0(i), 100*gT(i), b(i,:), LC4(i), LC3(i), ...
      ternario(isnan(ref(i)), '--', sprintf('%.1f', ref(i))));
end
P('2023: b(T+3) es 2026, construido con el primer semestre (provisorio). 2018: [T,T+3] = 2018-2021, todo PWT.\n');
P('Control: max |perdida - valor previo| en los 7 episodios = %.2f\n', max(abs(LC4(1:7)' - ref(1:7))));

%% 4a. Perdida contra el nivel previo (sin tendencia)
% Por que: mide solo cuanto cae el PIB por debajo del nivel de T-1 (no cuenta
% crecimiento perdido). max(0, .) hace que los anios por encima de T-1 sumen 0.
P('\n=== 4a. PERDIDA CONTRA EL NIVEL DE T-1 (sin tendencia): sum_{T..T+3} max(0, logY(T-1) - logY(t))*100 ===\n');
P('%6s | %7s %7s %7s %7s | %8s | %8s\n', 'T', 'c(T)', 'c(T+1)', 'c(T+2)', 'c(T+3)', 'suma', 'var. C');
for i = 1:n
    P('%6d | %7.2f %7.2f %7.2f %7.2f | %8.1f | %8.1f\n', T0(i), bN(i,:), LN(i), LC4(i));
end

%% 4b-c. Medidas de magnitud del Excel de LV 2020 para las crisis bancarias argentinas
% Por que: copiar valor, definicion y unidad tal como estan en el Excel
% (hojas "Crisis Resolution and Outcomes" y "Additional Details-Bk Crises").
fx = fullfile(dD, 'laeven_valencia', 'LaevenValencia2020_SBCD_II_data.xlsx');
% El Excel de LV no se redistribuye (ver datos/README.md). Es informativo: las secciones 4b y 4c
% solo copian sus valores; ningun parametro depende de el. Si falta, se omiten.
if exist(fx, 'file') == 2
R = readcell(fx, 'Sheet', 'Crisis Resolution and Outcomes', 'UseExcel', false);
P('\n=== 4b. EXCEL LV 2020, hoja "Crisis Resolution and Outcomes" (filas de Argentina) ===\n');
enc = R(1,:);
for r = 1:size(R,1)
    if ischar(R{r,1}) && startsWith(R{r,1}, 'Argentina')
        P('Fila %d:', r);
        for c = 1:11, P(' [%s] = %s;', limpiar(enc{c}), a_texto(R{r,c})); end
        P('\n');
    end
end
for r = 1:size(R,1)
    if ischar(R{r,1}) && startsWith(R{r,1}, '1/'), P('Notas al pie (fila %d):\n%s\n', r, R{r,1}); end
end
% Se lee sin Excel y con las fechas como texto (el formato depende del idioma
% de Windows; leerlas como fecha falla con meses en castellano).
A = readcell(fx, 'Sheet', 'Additional Details-Bk Crises', 'UseExcel', false, 'DatetimeType', 'text');
P('\n=== 4c. EXCEL LV 2020, hoja "Additional Details-Bk Crises", columnas B-E = Argentina 1980, 1989, 1995, 2001 ===\n');
for r = [2 3 6 7 9 10 13 14 15 16 17 18 19 20 26 27 29 30 31 32 33 34 35 36 37 38 40 41 45 46 47 48]
    P('Fila %2d %-55s | %s | %s | %s | %s\n', r, limpiar(A{r,1}), a_texto(A{r,2}), a_texto(A{r,3}), a_texto(A{r,4}), a_texto(A{r,5}));
end
P('Fila  4 (descripcion, columna D = 1995):\n%s\n', A{4,4});
else
    P('\n=== 4b-c. OMITIDAS: falta datos/originales/laeven_valencia/LaevenValencia2020_SBCD_II_data.xlsx ===\n');
end

%% 5. Episodios y duraciones
% Por que: un episodio es un bloque de anios consecutivos en los que hay al
% menos una crisis de cualquier tipo. Version I: solo anios de inicio de LV
% (bancaria, cambiaria, deuda soberana) + nuevos. Version II: las bancarias se
% extienden hasta su anio de fin LV (1980-82, 1989-91, 1995, 2001-03).
% Version III (sensibilidad): I + anios de reestructuracion de deuda de LV
% (1993, 2005, 2016) y 2020.
% Cambiarias: se usa el fechado con FMI fin de periodo + ventana V1, que es la
% serie y la regla que reproducen a LV (seccion 1); de 2018 a 2025 coincide con
% BCRA fin de anio + V1. Deuda nueva: 2019 (S&P default selectivo, 29/8/2019)
% y 2020 (impago del 22/5/2020 y reestructuracion).
banc = [1980 1989 1995 2001];  banc_fin = [1982 1991 1995 2003];
camb = lv_cc;  deud = [1982 1989 2001 2014];  reest = [1993 2005 2016];
nuevos_c = anio_f(anio_f >= 2018 & anio_f <= 2025 & cr_f1)';
nuevos_b = anio_b(anio_b >= 2018 & anio_b <= 2025 & cr_bf1)';
P('\nCambiarias 2018-2025 con FMI fin + V1: %s; con BCRA fin + V1: %s\n', num2str(nuevos_c), num2str(nuevos_b));
camb = [camb nuevos_c];  deud = [deud 2019 2020];
P('\n=== 5. EPISODIOS (bloques de anios consecutivos con alguna crisis) ===\n');
P('Bancarias LV: %s (fin: %s). Cambiarias: %s. Deuda: %s. Reestructuraciones LV: %s (+2020)\n', ...
  num2str(banc), num2str(banc_fin), num2str(camb), num2str(deud), num2str(reest));
extb = [];  for k = 1:numel(banc), extb = [extb banc(k):banc_fin(k)]; end %#ok<AGROW>
versiones = {'I  (solo anios de inicio)', unique([banc camb deud]); ...
             'II (bancarias hasta su fin LV)', unique([extb camb deud]); ...
             'III (I + reestructuraciones)', unique([banc camb deud reest 2020])};
for v = 1:size(versiones,1)
    a = versiones{v,2};
    cortes = [0 find(diff(a) > 1) numel(a)];
    P('\nVersion %s: %d anios de crisis en 1970-2025\n', versiones{v,1}, numel(a));
    P('%12s %9s   %s\n', 'episodio', 'duracion', 'tipos (B=bancaria inicio, b=bancaria en curso [solo II], C=cambiaria, D=deuda, R=reestructuracion)');
    dur = zeros(numel(cortes)-1, 1);
    for e = 1:numel(cortes)-1
        bloque = a(cortes(e)+1:cortes(e+1));  dur(e) = numel(bloque);
        tipos = '';
        for t = bloque
            et = sprintf('%d:', t);
            if any(banc == t), et = [et 'B']; elseif v == 2 && any(extb == t), et = [et 'b']; end
            if any(camb == t), et = [et 'C']; end
            if any(deud == t), et = [et 'D']; end
            if any(reest == t) || (v == 3 && t == 2020), et = [et 'R']; end
            tipos = [tipos ' ' et]; %#ok<AGROW>
        end
        P('%7d-%4d %9d   %s\n', bloque(1), bloque(end), dur(e), tipos);
    end
    P('Episodios: %d; duracion media %.2f anios; anios en crisis / 56 anios (1970-2025) = %.3f\n', ...
      numel(dur), mean(dur), sum(dur) / 56);
end

fclose(fout);
save('crisis_extendidas.mat', 'anio_p', 'xr', 'dep_p', 'anio_f', 'fin_f', 'dep_f', 'anio_b', 'prom_b', 'fin_b', 'dep_bp', 'dep_bf', ...
     'anio', 'Y', 'T0', 'LC4', 'LC3', 'LN', 'b', 'bN', 'gT', 'versiones');

%% Funciones auxiliares
function imprimir(fid, varargin)
% Imprime el mismo texto en pantalla y en el archivo de salida.
fprintf(varargin{:});  fprintf(fid, varargin{:});
end

function [c0, c1, c2] = criterio_lv(anio, dep, dep_previo)
% c0: cumple 30%/10pp. c1: ventana de 5 anios desde cada crisis fechada.
% c2: ventana de 5 anios aplicada solo dentro de rachas consecutivas.
% dep_previo: depreciacion del anio anterior al primero de la serie (NaN si no hay).
d1 = [dep_previo; dep(1:end-1)];
c0 = dep >= 30 & (dep - d1) >= 10;  c0(isnan(dep) | isnan(d1)) = false;
c1 = false(size(c0));  ult = -Inf;
for k = 1:numel(c0)
    if c0(k) && anio(k) - ult >= 5, c1(k) = true; ult = anio(k); end
end
c2 = false(size(c0));  ult = -Inf;
for k = 1:numel(c0)
    if c0(k)
        inicio_racha = (k == 1) || ~c0(k-1);
        if inicio_racha || anio(k) - ult >= 5, c2(k) = true; ult = anio(k); end
    end
end
end

function validar(P, nombre, fechados, lv, lo, hi)
% Compara los anios fechados con los de LV dentro de [lo, hi].
lv = lv(lv >= lo & lv <= hi);
faltan = setdiff(lv, fechados);  sobran = setdiff(fechados, lv);
P('  %s [%d-%d]: fechados %s | faltan de LV: %s | sobran: %s | %s\n', nombre, lo, hi, num2str(fechados(:)'), ...
  ternario(isempty(faltan), '-', num2str(faltan(:)')), ternario(isempty(sobran), '-', num2str(sobran(:)')), ...
  ternario(isempty(faltan) && isempty(sobran), 'REPRODUCE A LV', 'no reproduce'));
end

function T = leer_fmi(f)
% Lee un CSV SDMX del FMI y devuelve las columnas TIME_PERIOD y OBS_VALUE.
o = detectImportOptions(f, 'Delimiter', ',', 'NumHeaderLines', 0);
o.VariableNamesLine = 1;  o.DataLines = [2 Inf];
o = setvartype(o, {'TIME_PERIOD', 'OBS_VALUE'}, 'double');
T = readtable(f, o);  T = T(:, {'TIME_PERIOD', 'OBS_VALUE'});
end

function s = marca(x)
if x, s = 'X'; else, s = '.'; end
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end

function s = a_texto(x)
if ischar(x) || isstring(x), s = limpiar(x);
elseif isdatetime(x), s = datestr(x, 'mmm-yyyy');
elseif isnumeric(x) && ~isempty(x) && ~isnan(x), s = sprintf('%.6g', x);
else, s = '(vacio)';
end
end

function s = limpiar(x)
if ~(ischar(x) || isstring(x)), s = a_texto(x); return; end
s = regexprep(char(x), '\s+', ' ');  s = strtrim(s);
end
