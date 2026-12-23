%% calib_lambda.m  Bloque C: capital empresario / PIB y lambda implicito de Moll (2014)
% Que hace:
%  (1) De datos/procesados/stock_capital_por_activo.csv (cuadro 11 del Documento de
%      trabajo INDEC N.52, millones de pesos corrientes) arma el capital de las
%      empresas: K_emp = total - viviendas - infraestructura de gobierno, 2016-2025.
%  (2) De serie_cgi_10_26.xls, hoja VAB_pb, fila Total general, toma el VAB a
%      precios basicos corrientes anual. Los trimestres estan anualizados
%      (informe tecnico INDEC, p. 5), asi que el VAB anual es el PROMEDIO de
%      los 4 trimestres (= columna Total de INDEC), no la suma.
%  (3) Ky_emp = K_emp / VAB por anio.
%  (4) Credito a empresas % PIB anual: techo = BIS Q.AR.N.A.M.770.A (credito
%      total a empresas no financieras); piso = BIS Q.AR.P.B.M.770.A (credito
%      bancario al privado) x participacion de juridicas no financieras en los
%      prestamos del BCRA (cuadro XIX.1, hoja Prest-Tot).
%  (5) lambda = 1/(1 - (D/Y)/(K_emp/Y)), techo y piso, 2016-2025.
% Se corre con run_all.m.
clear; clc;
es_octave = exist('OCTAVE_VERSION', 'builtin') > 0;
if es_octave, pkg load io; end
dd = ruta_datos('originales');
anios = (2016:2025)';

%% 1. Capital de las empresas a precios corrientes
% Por que: en Moll (2014) el capital es el que usan los empresarios. Las
% viviendas (de los hogares) y la infraestructura del gobierno general (rutas,
% escuelas, hospitales) no son capital de empresas que piden credito. La
% infraestructura de empresas publicas y privadas SI queda (AN1122_S11).
% El CSV tiene una fila por anio y tipo de precio; se leen las filas
% "corrientes". Resultado esperado: K_emp cerca de la mitad del total.
fid = fopen(fullfile(ruta_datos('procesados'), 'stock_capital_por_activo.csv'), 'r');
enc = strsplit(fgetl(fid), ',');
C = zeros(0, numel(enc));  es_corr = false(0,1);
while true
  l = fgetl(fid);  if ~ischar(l), break; end
  f = strsplit(l, ',');
  es_corr(end+1,1) = strcmp(f{2}, 'corrientes');
  C(end+1,:) = str2double(f);               % la columna 2 (texto) queda NaN
end
fclose(fid);
C = C(es_corr, :);
col = @(nombre) C(:, strcmp(enc, nombre));
an_k = col('anio');
Ktot = col('total');  Kviv = col('viviendas');  Kgob = col('infraestructura_gobierno');
Kemp_all = Ktot - Kviv - Kgob;
K_emp = arrayfun(@(a) Kemp_all(an_k == a), anios);
K_tot = arrayfun(@(a) Ktot(an_k == a), anios);

%% 2. VAB nominal anual (precios basicos corrientes)
% Por que: denominador de K/Y. Se verifica que la serie sea nominal: entre
% 2016 y 2025 el VAB debe multiplicarse por mucho mas que el producto real
% (la inflacion acumulada es de varios miles por ciento).
% Resultado esperado: VAB 2016 ~ 7 billones de pesos (7e6 millones).
[an_v, tr_v, tot_v] = leer_cgi_total(fullfile(dd, 'indec', 'serie_cgi_10_26.xls'), 'VAB_pb', es_octave);
VAB = arrayfun(@(a) mean(tr_v(an_v == a, :)), anios);
fprintf('VAB anual = promedio de trimestres anualizados. Chequeo vs columna Total: dif. max %.2e\n', ...
        max(abs(VAB - arrayfun(@(a) tot_v(an_v == a), anios)) ./ VAB));
fprintf('VAB 2025 / VAB 2016 = %.1f (nominal: la inflacion acumulada es de este orden)\n', VAB(end)/VAB(1));
Ky_emp = K_emp ./ VAB;
Ky_tot = K_tot ./ VAB;

%% 3. Credito a empresas, % del PIB
% Por que: el techo es el credito total del BIS; el piso, el bancario por la
% participacion de las personas juridicas no financieras en los prestamos (BCRA).
archivos = {'BIS_Q.AR.N.A.M.770.A.csv', 'BIS_Q.AR.P.B.M.770.A.csv'};
bis = cell(2,1);
for k = 1:2
  fid = fopen(fullfile(dd, 'bis', archivos{k}), 'r');
  fgetl(fid);
  M = zeros(0,3);
  while true
    l = fgetl(fid);  if ~ischar(l), break; end
    f = strsplit(strtrim(l), ',', 'CollapseDelimiters', false);
    tp = f{end-4};
    M(end+1,:) = [str2double(tp(1:4)), str2double(tp(end)), str2double(f{end-3})];
  end
  fclose(fid);
  bis{k} = M;
end
raw = leer_hoja(fullfile(dd, 'bcra', 'perser_priv.xls'), 'Prest-Tot', es_octave);
cod = {'perfecha', 'tot_priv', 'tot_fis', 'tot_jur', 'tot_jur_otr'};
cl = zeros(1, numel(cod));
for k = 1:numel(cod)
  [~, c] = find(cellfun(@(v) ischar(v) && strcmp(strtrim(v), cod{k}), raw));
  cl(k) = c(1);
end
fecha = raw(:, cl(1));
esnum = cellfun(@(v) isnumeric(v) && ~isempty(v) && ~isnan(v), fecha);
B = nan(size(raw,1), 5);
for k = 1:5, B(esnum, k) = cellfun(@a_numero, raw(esnum, cl(k))); end
B = B(esnum, :);
mes = mod(B(:,1), 100);
B = B(mes >= 1 & mes <= 12 & ~isnan(B(:,2)), :);
anio_b = floor(B(:,1)/100);  trim_b = ceil(mod(B(:,1), 100)/3);
sh_m = B(:,5) ./ (B(:,3) + B(:,5));
Q = bis{2};  s_q = nan(size(Q,1), 1);
for i = 1:size(Q,1)
  m = anio_b == Q(i,1) & trim_b == Q(i,2);
  if any(m), s_q(i) = mean(sh_m(m)); end
end
piso_q = Q(:,3) .* s_q;
techo = arrayfun(@(a) mean(bis{1}(bis{1}(:,1) == a, 3)), anios);
piso  = arrayfun(@(a) mean(piso_q(Q(:,1) == a & ~isnan(piso_q))), anios);

%% 4. lambda implicito
% Por que: con todos los empresarios restringidos, k = lambda*a para cada uno,
% asi que el credito agregado es D = K - A = K(1 - 1/lambda); despejando,
% lambda = 1/(1 - D/K), con D/K = (D/Y)/(K/Y). Ojo con los denominadores: el
% BIS expresa el credito en % del PIB (a precios de mercado) y Ky_emp usa el
% VAB a precios basicos (sin impuestos a los productos), que es menor que el
% PIB; por eso (D/PIB)/(K/VAB) subestima D/K en la proporcion VAB/PIB, y
% lambda queda algo subestimado. Resultado esperado: lambda techo ~ 1.1-1.2.
lam_techo = 1 ./ (1 - (techo/100) ./ Ky_emp);
lam_piso  = 1 ./ (1 - (piso/100)  ./ Ky_emp);

%% 5. Tabla y promedios
txt = sprintf('Anio   K_tot/VAB  K_emp/VAB  Cred.techo  Cred.piso  Lam.techo  Lam.piso\n');
for i = 1:numel(anios)
  txt = [txt sprintf('%d   %7.3f    %7.3f    %8.2f   %8.2f   %8.4f  %8.4f\n', anios(i), ...
         Ky_tot(i), Ky_emp(i), techo(i), piso(i), lam_techo(i), lam_piso(i))];
end
txt = [txt sprintf('Promedio 2016-2025: K_tot/VAB %.3f, K_emp/VAB %.3f, credito techo %.2f%%, piso %.2f%%\n', ...
       mean(Ky_tot), mean(Ky_emp), mean(techo), mean(piso))];
txt = [txt sprintf('Promedio 2016-2025: lambda techo %.4f, lambda piso %.4f\n', mean(lam_techo), mean(lam_piso))];
txt = [txt sprintf('lambda con promedios (1/(1-mean(D/Y)/mean(K/Y))): techo %.4f, piso %.4f\n', ...
       1/(1 - mean(techo)/100/mean(Ky_emp)), 1/(1 - mean(piso)/100/mean(Ky_emp)))];
fprintf('%s', txt);
lambda_techo = mean(lam_techo);  lambda_piso = mean(lam_piso);  Ky_emp_media = mean(Ky_emp);
save('calib_lambda.mat', 'lambda_techo', 'lambda_piso', 'Ky_emp_media', 'Ky_emp', 'Ky_tot', ...
     'lam_techo', 'lam_piso', 'techo', 'piso', 'VAB', 'K_emp', 'anios');
fid = fopen('salida_calib_lambda.txt', 'w');  fprintf(fid, '%s', txt);  fclose(fid);
