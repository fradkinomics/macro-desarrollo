%% calib_delta.m  Bloque B: tasa de depreciacion delta (Penn World Table 11.0)
% Que hace: lee pwt110.xlsx (hoja Data), filas con countrycode = ARG, columna
% delta (tasa de depreciacion promedio del stock de capital, que la PWT arma
% ponderando la depreciacion de cada activo por su peso en el stock), y
% promedia 2004-2023. De paso guarda rtfpna (TFP a precios nacionales
% constantes, 2021 = 1) de Argentina.
% Se corre con run_all.m.
clear; clc;
es_octave = exist('OCTAVE_VERSION', 'builtin') > 0;
if es_octave, pkg load io; end
dd = ruta_datos('originales');

%% 1. Lectura de la hoja Data
% Por que: la PWT completa trae todos los paises; las columnas se ubican por
% nombre en la fila de encabezado. Resultado esperado: 74 filas de ARG (1950-2023).
raw = leer_hoja(fullfile(dd, 'pwt', 'pwt110.xlsx'), 'Data', es_octave);
enc = raw(1,:);
cc  = find(strcmp(enc, 'countrycode'));  cy = find(strcmp(enc, 'year'));
cd  = find(strcmp(enc, 'delta'));        ct = find(strcmp(enc, 'rtfpna'));
arg = find(cellfun(@(v) ischar(v) && strcmp(v, 'ARG'), raw(:, cc)));
anio_pwt  = cellfun(@a_numero, raw(arg, cy));
delta_pwt = cellfun(@a_numero, raw(arg, cd));
tfp_pwt   = cellfun(@a_numero, raw(arg, ct));
fprintf('PWT ARG: %d filas, %d-%d\n', numel(arg), min(anio_pwt), max(anio_pwt));

%% 2. Promedio 2004-2023
% Por que: mismo periodo que el resto de la calibracion con datos de
% capital (el stock de INDEC empieza en 2004; la PWT termina en 2023).
% Resultado esperado: delta cerca de 0.035.
m = anio_pwt >= 2004 & anio_pwt <= 2023;
delta = mean(delta_pwt(m));
txt = sprintf('delta PWT ARG: promedio 2004-2023 = %.4f (min %.4f en %d, max %.4f en %d)\n', ...
      delta, min(delta_pwt(m)), anio_pwt(find(m & delta_pwt == min(delta_pwt(m)), 1)), ...
      max(delta_pwt(m)), anio_pwt(find(m & delta_pwt == max(delta_pwt(m)), 1)));
txt = [txt sprintf('delta PWT ARG: promedio 1975-2023 = %.4f\n', mean(delta_pwt(anio_pwt >= 1975)))];
fprintf('%s', txt);
save('calib_delta.mat', 'delta', 'anio_pwt', 'delta_pwt', 'tfp_pwt');
fid = fopen('salida_calib_delta.txt', 'w');  fprintf(fid, '%s', txt);  fclose(fid);
