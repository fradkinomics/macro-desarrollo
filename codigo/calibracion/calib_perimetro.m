%% calib_perimetro.m  Bloque G2: alpha, K/Y y lambda con un perimetro consistente (sin vivienda)
% Que hace: el modelo es de capital empresario, asi que la vivienda sale de los
% dos lados. En calib_lambda.m el capital ya excluye viviendas, pero alpha (y
% el VAB del denominador de K/Y) incluian el sector de actividades
% inmobiliarias, cuyo excedente es sobre todo el alquiler (efectivo e
% imputado) de las viviendas. Aca:
%   alpha_emp  = EEB/(EEB+RTA) del total MENOS inmobiliarias
%   alpha_emp2 = idem, sin inmobiliarias NI administracion publica
%   VAB_emp    = VAB total - VAB de inmobiliarias;   Ky_emp2 = K_emp / VAB_emp
%   lambda techo y piso con D/K_emp = (D/Y)*(VAB_total/K_emp)
%   beta implicito = Ky/(alpha + Ky*(1-delta))  (formula del bloque F)
% Las filas se ubican por el NOMBRE en serie_cgi_10_26.xls (leer_cgi_fila.m).
% Se corre con run_all.m.
clear; clc;
es_octave = exist('OCTAVE_VERSION', 'builtin') > 0;
if es_octave, pkg load io; end
dd  = ruta_datos('originales');
arc = fullfile(dd, 'indec', 'serie_cgi_10_26.xls');
C = load('calib_lambda.mat');  B = load('calib_delta.mat');
anios = (2016:2025)';

%% 1. Lectura de las filas: total, inmobiliarias, administracion publica
% Por que: hacen falta RTA, EEB y VAB de cada una. Anual = promedio de los 4
% trimestres anualizados. En administracion publica el EEB es '///' (INDEC
% no le imputa excedente): se toma como 0. Resultado esperado: los nombres
% "Actividades inmobiliarias, empresariales y de alquiler" y
% "Administracion publica y defensa; ...".
filas = {'Total general', 'Actividades inmobiliarias', 'Administraci'};
hojas = {'RTA', 'EEB', 'VAB_pb'};
X = zeros(numel(anios), numel(hojas), numel(filas));
txt = '';
for f = 1:numel(filas)
  for h = 1:numel(hojas)
    [an, tr, nom] = leer_cgi_fila(arc, hojas{h}, filas{f}, es_octave);
    v = arrayfun(@(a) mean(tr(an == a, :)), anios);
    v(isnan(v)) = 0;                         % '///' = no corresponde
    X(:, h, f) = v;
  end
  txt = [txt sprintf('Fila %d: "%s"\n', f, nom)];
end
RTA = squeeze(X(:,1,:));  EEB = squeeze(X(:,2,:));  VAB = squeeze(X(:,3,:));
txt = [txt sprintf('Peso en el VAB (prom. 2016-2025): inmobiliarias %.3f, adm. publica %.3f\n', ...
       mean(VAB(:,2)./VAB(:,1)), mean(VAB(:,3)./VAB(:,1)))];
txt = [txt sprintf('EEB/VAB de inmobiliarias (prom.): %.3f; EEB de adm. publica: %.1f (cero)\n', ...
       mean(EEB(:,2)./VAB(:,2)), sum(EEB(:,3)))];

%% 2. alpha con perimetro empresario
% Resultado esperado: alpha_emp algo menor que alpha_G = 0.479, porque
% inmobiliarias tiene un excedente muy alto en proporcion a sus salarios.
aE  = (EEB(:,1) - EEB(:,2)) ./ (EEB(:,1) - EEB(:,2) + RTA(:,1) - RTA(:,2));
aE2 = (EEB(:,1) - EEB(:,2) - EEB(:,3)) ./ ...
      (EEB(:,1) - EEB(:,2) - EEB(:,3) + RTA(:,1) - RTA(:,2) - RTA(:,3));

%% 3. K/Y y lambda con VAB sin inmobiliarias
% Por que: K_emp no incluye viviendas, asi que el producto del denominador
% tampoco debe incluir el alquiler de las viviendas. Para lambda: el BIS da
% el credito en % del PIB. El nivel del credito es D = (D/Y)*PIB, y se
% aproxima el PIB por el VAB total (no hay PIB nominal en la carpeta; el PIB
% es algo mayor que el VAB porque suma los impuestos a los productos, asi que
% D queda algo subestimado). Entonces D/K_emp = (D/Y)*(VAB_total/K_emp), sin
% importar que VAB se use en el denominador de K/Y del modelo.
VAB_emp = VAB(:,1) - VAB(:,2);
Ky_emp2 = C.K_emp ./ VAB_emp;
DK_t = (C.techo/100) .* VAB(:,1) ./ C.K_emp;
DK_p = (C.piso/100)  .* VAB(:,1) ./ C.K_emp;
lam_t2 = 1 ./ (1 - DK_t);  lam_p2 = 1 ./ (1 - DK_p);

%% 4. Tabla, promedios y beta implicito
txt = [txt sprintf('\nAnio  alpha_emp  alpha_emp2  VAB_emp/VAB  Ky_emp2   D/K techo  D/K piso  lam techo  lam piso\n')];
for i = 1:numel(anios)
  txt = [txt sprintf('%d   %.4f     %.4f      %.4f     %.4f    %.4f    %.4f    %.4f    %.4f\n', anios(i), ...
         aE(i), aE2(i), VAB_emp(i)/VAB(i,1), Ky_emp2(i), DK_t(i), DK_p(i), lam_t2(i), lam_p2(i))];
end
alpha_emp = mean(aE);  alpha_emp2 = mean(aE2);  Ky2 = mean(Ky_emp2);
lambda_techo2 = mean(lam_t2);  lambda_piso2 = mean(lam_p2);
beta_f  = Ky2/(alpha_emp  + Ky2*(1 - B.delta));
beta_f2 = Ky2/(alpha_emp2 + Ky2*(1 - B.delta));
txt = [txt sprintf('Promedio 2016-2025: alpha_emp %.4f, alpha_emp2 (sin adm. pub.) %.4f, Ky_emp2 %.4f\n', ...
       alpha_emp, alpha_emp2, Ky2)];
txt = [txt sprintf('Promedio 2016-2025: lambda techo %.4f, piso %.4f\n', lambda_techo2, lambda_piso2)];
txt = [txt sprintf('beta implicito (formula F, delta %.4f): con alpha_emp %.4f; con alpha_emp2 %.4f\n', ...
       B.delta, beta_f, beta_f2)];
fprintf('%s', txt);
save('calib_perimetro.mat', 'alpha_emp', 'alpha_emp2', 'Ky2', 'Ky_emp2', 'lambda_techo2', 'lambda_piso2', ...
     'lam_t2', 'lam_p2', 'aE', 'aE2', 'beta_f', 'beta_f2', 'anios');
fid = fopen('salida_calib_perimetro.txt', 'w');  fprintf(fid, '%s', txt);  fclose(fid);
