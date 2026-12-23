%% calib_alpha.m  Bloque A: participacion del capital alpha (INDEC, cuenta de generacion del ingreso)
% Que hace: lee de serie_cgi_10_26.xls las hojas RTA (remuneracion al trabajo
% asalariado), IBM (ingreso mixto bruto), EEB (excedente de explotacion bruto)
% y VAB_pb, fila "Total general" (total economia), 2016-2025, y calcula tres
% medidas de alpha por anio y su promedio:
%   alpha_G    = EEB/(EEB+RTA)          (Gollin 2002: el ingreso mixto se reparte
%                                         entre capital y trabajo en la misma
%                                         proporcion que el resto de la economia)
%   alpha_bajo = EEB/(RTA+IBM+EEB)      (todo el ingreso mixto es trabajo)
%   alpha_alto = (EEB+IBM)/(RTA+IBM+EEB) (todo el ingreso mixto es capital)
% Los impuestos netos a la produccion (T-S) quedan fuera del denominador en las
% tres: no son pago a ningun factor. Se corre con run_all.m.
clear; clc;
es_octave = exist('OCTAVE_VERSION', 'builtin') > 0;
if es_octave, pkg load io; end
dd  = ruta_datos('originales');
arc = fullfile(dd, 'indec', 'serie_cgi_10_26.xls');

%% 1. Lectura de las cuatro hojas
% Por que: los tres componentes del ingreso por anio. Se suman los 4 trimestres
% (como son valores anualizados, sumar o promediar da el mismo cociente).
% Resultado esperado: 2016-2025 con 4 trimestres cada uno; 2026 incompleto, se descarta.
hojas = {'RTA', 'IBM', 'EEB', 'VAB_pb'};
S = struct();
for h = 1:numel(hojas)
  [an, tr, tot] = leer_cgi_total(arc, hojas{h}, es_octave);
  S.(strrep(hojas{h}, 'VAB_pb', 'VAB')).an  = an;
  S.(strrep(hojas{h}, 'VAB_pb', 'VAB')).tr  = tr;
  S.(strrep(hojas{h}, 'VAB_pb', 'VAB')).tot = tot;
end
anios = (2016:2025)';
suma = @(X) arrayfun(@(a) sum(X.tr(X.an == a, :)), anios);
RTA = suma(S.RTA);  IBM = suma(S.IBM);  EEB = suma(S.EEB);  VAB = suma(S.VAB);

%% 2. Chequeos de consistencia
% Por que: confirmar que la lectura es correcta. (i) la columna Total de INDEC
% es el promedio de los trimestres (valores anualizados); (ii) VAB = RTA + IBM
% + EEB + (T-S), asi que RTA+IBM+EEB debe ser casi todo el VAB (T-S es ~ -1%).
tot_vab = arrayfun(@(a) S.VAB.tot(S.VAB.an == a), anios);
fprintf('Chequeo Total INDEC = promedio de trimestres: dif. relativa max %.2e\n', ...
        max(abs(tot_vab - VAB/4) ./ tot_vab));
fprintf('Chequeo (RTA+IBM+EEB)/VAB: min %.4f, max %.4f (debe ser ~1.01)\n', ...
        min((RTA+IBM+EEB)./VAB), max((RTA+IBM+EEB)./VAB));

%% 3. Las tres medidas de alpha
% Resultado esperado: alpha_G ~ 0.45-0.50, alpha_bajo ~ 0.40, alpha_alto ~ 0.55.
aG = EEB ./ (EEB + RTA);
aB = EEB ./ (RTA + IBM + EEB);
aA = (EEB + IBM) ./ (RTA + IBM + EEB);
txt = sprintf('Anio   RTA/VAB  IBM/VAB  EEB/VAB  alpha_G  alpha_bajo  alpha_alto\n');
for i = 1:numel(anios)
  txt = [txt sprintf('%d   %.4f   %.4f   %.4f   %.4f   %.4f      %.4f\n', anios(i), ...
         RTA(i)/VAB(i), IBM(i)/VAB(i), EEB(i)/VAB(i), aG(i), aB(i), aA(i))];
end
txt = [txt sprintf('Promedio 2016-2025: alpha_G %.4f, alpha_bajo %.4f, alpha_alto %.4f\n', ...
       mean(aG), mean(aB), mean(aA))];
fprintf('%s', txt);
alpha_G = mean(aG);  alpha_bajo = mean(aB);  alpha_alto = mean(aA);
save('calib_alpha.mat', 'alpha_G', 'alpha_bajo', 'alpha_alto', 'aG', 'aB', 'aA', 'anios');
fid = fopen('salida_calib_alpha.txt', 'w');  fprintf(fid, '%s', txt);  fclose(fid);
