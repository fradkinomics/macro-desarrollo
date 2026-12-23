%% estimar_rho.m  Persistencia del talento (rho) con el panel WBES Argentina 2006-2010-2017
% Que hace: arma x = log(VA/k) (producto medio del capital, proxy de log z) por
% firma manufacturera y ronda, lo corrige por celda ronda x anio fiscal x sector,
% recorta 1% en cada punta, une las firmas por panelid en los pares 2006-2010 (P1)
% y 2010-2017 (P2), y estima rho de tres maneras: rho_h = corr^(1/h) en cada par,
% y rho_ratio = (corr_P2/corr_P1)^(1/(hP2-4)), que corrige por error de medicion
% si corr_h = kappa*rho^h. Despues corre robustez y un chequeo con datos simulados.
% Salida: salida_estimar_rho.txt (todos los numeros). Corre en Matlab y en Octave.
clear;

%% 0. Rutas, semilla y archivo de salida
% Rutas relativas a la carpeta de este script , asi corre desde
% cualquier directorio de trabajo. Semilla fija: el bootstrap y la simulacion
% dan siempre lo mismo.
base = fileparts(mfilename('fullpath'));
if isempty(base), base = pwd; end
archivo = fullfile(base, '..', '..', '..', 'datos', 'originales', 'wbes', 'Argentina_2006_2010_2017.csv');
fid = fopen(fullfile(base, 'salida_estimar_rho.txt'), 'w');
out = @(varargin) fprintf(fid, varargin{:});
rand('seed', 1);  randn('seed', 1);
B = 2000;
out('estimar_rho.m - salida\n');
out('Datos: %s\n\n', 'datos/originales/wbes/Argentina_2006_2010_2017.csv');

%% 1. Lectura
% Solo las columnas que se usan. Resultado esperado: 3108 filas (1063 + 1054 + 991).
cols = {'panelid','year','a0','d2','n2e','n7a','d1a2','a4b','_2017_a20y','wmedian'};
M = rho_leer_csv(archivo, cols);
out('Filas leidas: %d\n', size(M,1));

%% 2. Especificacion principal
% Celda = ronda x anio fiscal x sector 2 digitos; celdas con < 5 firmas -> resto; recorte 1%.
opc = struct('por_sector', true, 'recorte', true, 'min_celda', 5);
P = rho_preparar(M, opc);

%% 3. Descriptivos
% Conteos por paso del filtro, anio fiscal, origen del sector, celdas, media y desvio de x.
anios = [2006 2010 2017];
out('\n=== 1. DESCRIPTIVOS ===\n');
out('N por ronda en cada paso (cada paso exige los anteriores):\n');
out('%-6s %8s %8s %8s %8s %8s %8s %10s\n', 'ronda', 'total', 'manuf', 'd2>0', 'n2e>0', 'VA>0', 'n7a>0', 'recortado');
for r = 1:3, out('%-6d %8d %8d %8d %8d %8d %8d %10d\n', anios(r), P.conteo(r,:)); end
out('Firmas sacadas por el recorte en cada punta: %d, %d, %d\n', P.n_recorte);
out('\nAnio fiscal en la ronda 2017 (firmas validas): FY2016 = %d, FY2017 = %d, imputadas 2016 por faltante = %d\n', ...
    sum(P.valida & P.ronda==3 & P.fy==2016 & ~P.fy_imputado), sum(P.valida & P.ronda==3 & P.fy==2017), sum(P.valida & P.fy_imputado));
out('Sector tomado de a4b (d1a2 faltante o negativo), firmas validas por ronda: %d, %d, %d\n', ...
    sum(P.valida & P.ronda==1 & P.sec_de_a4b), sum(P.valida & P.ronda==2 & P.sec_de_a4b), sum(P.valida & P.ronda==3 & P.sec_de_a4b));
out('Firmas validas con sector fuera de manufactura (ISIC 2 digitos < 15 o > 37): %d, %d, %d\n', ...
    sum(P.valida & P.ronda==1 & (P.sec<15 | P.sec>37)), sum(P.valida & P.ronda==2 & (P.sec<15 | P.sec>37)), sum(P.valida & P.ronda==3 & (P.sec<15 | P.sec>37)));
out('\nCeldas (ronda x anio fiscal): celdas propias con >= 5 firmas, firmas en "resto", firmas totales\n');
for i = 1:size(P.info_celdas,1)
  out('  ronda %d FY%d: %3d celdas, %3d firmas en resto, %4d firmas\n', anios(P.info_celdas(i,1)), P.info_celdas(i,2:5));
end
out('Total de firmas en "resto de manufactura": %d\n', sum(P.info_celdas(:,4)));
out('\nx = log(VA/k)            media     desvio      N\n');
for r = 1:3
  s = P.valida & P.ronda == r;
  out('  %d sin corregir    %9.4f %9.4f %6d\n', anios(r), mean(P.x(s)), std(P.x(s)), sum(s));
  s = P.keep & P.ronda == r;
  out('  %d corr.+recorte   %9.4f %9.4f %6d\n', anios(r), mean(P.xd(s)), std(P.xd(s)), sum(s));
end

%% 4. Pares, correlaciones y rho_h
% Para cada par: N, cambio de sector, h, correlacion de Pearson, IC de Fisher,
% rho_h = corr^(1/h) con su IC (se transforman los extremos del IC de corr).
Q1 = rho_par(P, 1, 2);
Q2 = rho_par(P, 2, 3);
out('\n=== 2. PARES ===\n');
nombres = {'P1 2006-2010', 'P2 2010-2017'};
QQ = {Q1, Q2};
for p = 1:2
  Q = QQ{p};
  out('%s: N = %d; h: media %.4f, min %d, max %d\n', nombres{p}, Q.N, mean(Q.h), min(Q.h), max(Q.h));
  out('  cambiaron de sector a 2 digitos: %d de %d (%d con algun sector tomado de a4b)\n', ...
      sum(Q.sec1 ~= Q.sec2), Q.N, sum((Q.sec1 ~= Q.sec2) & (Q.a4b1 | Q.a4b2)));
end
out('  P2 por anio fiscal 2017: FY2016 (h=7) = %d, FY2017 (h=8) = %d\n', sum(Q2.h==7), sum(Q2.h==8));

out('\n%-26s %5s %6s %8s %8s %8s %8s %8s %8s\n', 'muestra', 'N', 'h', 'corr', 'IC_inf', 'IC_sup', 'rho_h', 'rho_inf', 'rho_sup');
sub = {Q1, Q2, Q2, Q2};  filtro = {true(Q1.N,1), true(Q2.N,1), Q2.h==7, Q2.h==8};
etiq = {'P1 2006-2010', 'P2 2010-2017 (h medio)', 'P2 solo FY2016 (h=7)', 'P2 solo FY2017 (h=8)'};
for i = 1:4
  Q = sub{i}; f = filtro{i};
  N = sum(f);  h = mean(Q.h(f));
  c = rho_corr(Q.x1(f), Q.x2(f));
  [li, ls] = rho_fisher(c, N);
  out('%-26s %5d %6.3f %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f\n', etiq{i}, N, h, c, li, ls, ...
      rho_raiz(c,h), rho_raiz(li,h), rho_raiz(ls,h));
end
out('(rho_inf = NaN significa que el extremo inferior del IC de corr es <= 0)\n');

%% 5. Correccion por error de medicion y bootstrap
% rho_ratio = (c2/c1)^(1/(hP2-4)); kappa = c1/rho^4. IC: bootstrap de firmas
% dentro de cada par por separado; en cada replica se recalcula h medio de P2.
c1 = rho_corr(Q1.x1, Q1.x2);  c2 = rho_corr(Q2.x1, Q2.x2);  h2 = mean(Q2.h);
[rr, kk, cod] = rho_ratio(c1, c2, 4, h2);
out('\n=== 3. CORRECCION POR ERROR DE MEDICION ===\n');
out('corr_P1 = %.4f, corr_P2 = %.4f, hP2 = %.4f, c2/c1 = %.4f\n', c1, c2, h2, c2/c1);
out('rho_ratio = %.4f, kappa = %.4f (codigo %d: 0 ok, 1 corr<=0, 2 ratio>=1)\n', rr, kk, cod);
c27 = rho_corr(Q2.x1(Q2.h==7), Q2.x2(Q2.h==7));
[rr7, kk7] = rho_ratio(c1, c27, 4, 7);
out('Variante con P2 solo FY2016 (h=7 exacto): corr = %.4f, rho_ratio = %.4f, kappa = %.4f\n', c27, rr7, kk7);

rand('seed', 1);
R = rho_bootstrap(Q1, Q2, B, false);
out('\nBootstrap: %d replicas\n', B);
out('  replicas con corr_P1 <= 0 o corr_P2 <= 0 (codigo 1): %d\n', sum(R.cod==1));
out('  replicas con ratio >= 1, rho >= 1 (codigo 2): %d\n', sum(R.cod==2));
out('  replicas con rho definido en (0,1): %d\n', sum(R.cod==0));
out('  percentiles 2.5 / 50 / 97.5\n');
out('    corr_P1          %8.4f %8.4f %8.4f\n', rho_percentil(R.c1,2.5), rho_percentil(R.c1,50), rho_percentil(R.c1,97.5));
out('    corr_P2          %8.4f %8.4f %8.4f\n', rho_percentil(R.c2,2.5), rho_percentil(R.c2,50), rho_percentil(R.c2,97.5));
out('    rho_ratio (A)    %8.4f %8.4f %8.4f   [A: solo replicas con rho definido]\n', rho_percentil(R.rho,2.5), rho_percentil(R.rho,50), rho_percentil(R.rho,97.5));
out('    kappa (A)        %8.4f %8.4f %8.4f\n', rho_percentil(R.kappa,2.5), rho_percentil(R.kappa,50), rho_percentil(R.kappa,97.5));
% Tratamiento B (censura): ratio >= 1 -> rho = 1; corr <= 0 o ratio <= 0 -> rho = 0.
rc = R.rho;  rc(R.cod==2) = 1;  rc(R.cod==1) = 0;
out('    rho_ratio (B)    %8.4f %8.4f %8.4f   [B: todas, censurando rho=1 si ratio>=1 y rho=0 si alguna corr<=0]\n', ...
    rho_percentil(rc,2.5), rho_percentil(rc,50), rho_percentil(rc,97.5));
out('  P(rho_ratio > 0.9) en el bootstrap (tratamiento B): %.4f\n', mean(rc > 0.9));

%% 6. Robustez
% Misma cuenta con: (a) sin recorte; (b) celda solo ronda x anio fiscal;
% (c) correlacion ponderada con wmedian del primer anio del par.
out('\n=== 4. ROBUSTEZ ===\n');
out('%-28s %5s %5s %8s %8s %7s %8s %8s %8s %8s %18s %5s %5s\n', 'variante', 'N1', 'N2', 'corr_P1', 'corr_P2', 'hP2', 'rho_4', 'rho_hP2', 'rho_rat', 'kappa', 'IC95 rho_rat (A)', 'cod1', 'cod2');
var_nom = {'principal', '(a) sin recorte', '(b) sin sector', '(c) ponderada wmedian'};
var_opc = {opc, opc, opc, opc};
var_opc{2}.recorte = false;  var_opc{3}.por_sector = false;
var_pon = [false false false true];
for v = 1:4
  Pv = rho_preparar(M, var_opc{v});
  A1 = rho_par(Pv, 1, 2);  A2 = rho_par(Pv, 2, 3);
  if var_pon(v), w1 = A1.w1; w2 = A2.w1; else, w1 = []; w2 = []; end
  a1 = rho_corr(A1.x1, A1.x2, w1);  a2 = rho_corr(A2.x1, A2.x2, w2);  hh = mean(A2.h);
  [rv, kv] = rho_ratio(a1, a2, 4, hh);
  rand('seed', 1);
  Rv = rho_bootstrap(A1, A2, B, var_pon(v));
  out('%-28s %5d %5d %8.4f %8.4f %7.4f %8.4f %8.4f %8.4f %8.4f   [%6.4f, %6.4f] %5d %5d\n', var_nom{v}, A1.N, A2.N, a1, a2, hh, ...
      rho_raiz(a1,4), rho_raiz(a2,hh), rv, kv, rho_percentil(Rv.rho,2.5), rho_percentil(Rv.rho,97.5), sum(Rv.cod==1), sum(Rv.cod==2));
end
out('(rho_4 = corr_P1^(1/4); rho_hP2 = corr_P2^(1/hP2); IC por bootstrap de %d replicas, solo replicas con rho definido)\n', B);

% (d) Firmas presentes (validas y no recortadas) en las tres rondas.
i1 = find(P.keep & P.ronda==1);  i2 = find(P.keep & P.ronda==2);  i3 = find(P.keep & P.ronda==3);
ids = intersect(intersect(P.panelid(i1), P.panelid(i2)), P.panelid(i3));
X = zeros(numel(ids), 3);  FY = zeros(numel(ids), 3);
for r = 1:3
  ir = find(P.keep & P.ronda==r);
  [~, loc] = ismember(ids, P.panelid(ir));
  X(:,r) = P.xd(ir(loc));  FY(:,r) = P.fy(ir(loc));
end
C = corrcoef(X);
h12 = 4;  h23 = mean(FY(:,3) - FY(:,2));  h13 = mean(FY(:,3) - FY(:,1));
out('\n(d) Firmas en las tres rondas: N = %d\n', numel(ids));
out('    matriz de correlaciones de x corregido (2006, 2010, 2017):\n');
for r = 1:3, out('      %8.4f %8.4f %8.4f\n', C(r,:)); end
out('    h medios: 2006-2010 = %d, 2010-2017 = %.4f, 2006-2017 = %.4f\n', h12, h23, h13);
out('    rho_h: 2006-2010 = %.4f, 2010-2017 = %.4f, 2006-2017 = %.4f\n', rho_raiz(C(1,2),h12), rho_raiz(C(2,3),h23), rho_raiz(C(1,3),h13));
[rd1, kd1] = rho_ratio(C(1,2), C(2,3), 4, h23);
[rd2, kd2] = rho_ratio(C(1,2), C(1,3), 4, h13);
out('    rho_ratio con (2006-2010, 2010-2017) = %.4f, kappa = %.4f\n', rd1, kd1);
out('    rho_ratio con (2006-2010, 2006-2017) = %.4f, kappa = %.4f\n', rd2, kd2);

%% 7. Chequeo del codigo con datos simulados
% Proceso BKS con rho = 0.9, ruido con kappa = 0.7, eta = 4.84 (cola de la Pareto
% de main_D.m). (i) 5000 firmas por par: las funciones deben devolver
% corr_h aprox. kappa*rho^h, rho_ratio aprox. 0.9 y kappa aprox. 0.7.
out('\n=== 5. CHEQUEO CON DATOS SIMULADOS (rho = 0.9, kappa = 0.7) ===\n');
rho0 = 0.9;  kap0 = 0.7;  eta = 4.84;
rand('seed', 1);  randn('seed', 1);
[s1a, s1b] = rho_sim(5000, rho0, kap0, 4, eta);
[s2a, s2b] = rho_sim(5000, rho0, kap0, 7, eta);
cs1 = rho_corr(s1a, s1b);  cs2 = rho_corr(s2a, s2b);
[rs, ks] = rho_ratio(cs1, cs2, 4, 7);
out('(i) N = 5000 por par\n');
out('    h=4: corr = %.4f (teorica %.4f); corr^(1/4) = %.4f (sesgado hacia abajo por el ruido)\n', cs1, kap0*rho0^4, rho_raiz(cs1,4));
out('    h=7: corr = %.4f (teorica %.4f); corr^(1/7) = %.4f\n', cs2, kap0*rho0^7, rho_raiz(cs2,7));
out('    rho_ratio = %.4f, kappa = %.4f\n', rs, ks);
% Chequeo de rho_corr: sin pesos (y con pesos iguales) tiene que coincidir con corrcoef.
cc = corrcoef(s1a, s1b);
out('    rho_corr vs corrcoef: %.10f vs %.10f; con pesos iguales a 3: %.10f\n', cs1, cc(1,2), rho_corr(s1a, s1b, 3*ones(5000,1)));

% (ii) Agregado: Monte Carlo con el tamanio de los datos (N de P1 y de P2, y la
% mezcla de h = 7 / 8 de P2), para ver cuanto puede moverse rho_ratio solo por
% muestreo cuando el valor verdadero es rho = 0.9 y kappa = 0.7.
nMC = 1000;
rMC = NaN(nMC,1);  kMC = NaN(nMC,1);  codMC = zeros(nMC,1);
rand('seed', 2);  randn('seed', 2);
for m = 1:nMC
  [a, b] = rho_sim(Q1.N, rho0, kap0, 4, eta);
  [c, d] = rho_sim(Q2.N, rho0, kap0, Q2.h, eta);
  [rMC(m), kMC(m), codMC(m)] = rho_ratio(rho_corr(a,b), rho_corr(c,d), 4, mean(Q2.h));
end
out('(ii) Monte Carlo, %d muestras con N1 = %d, N2 = %d y los h de P2 de los datos (h medio %.4f)\n', nMC, Q1.N, Q2.N, mean(Q2.h));
out('    rho definido en %d de %d (codigo 1: %d, codigo 2: %d)\n', sum(codMC==0), nMC, sum(codMC==1), sum(codMC==2));
out('    rho_ratio: percentiles 2.5 / 50 / 97.5 = %.4f / %.4f / %.4f (entre las definidas)\n', rho_percentil(rMC,2.5), rho_percentil(rMC,50), rho_percentil(rMC,97.5));
out('    kappa:     percentiles 2.5 / 50 / 97.5 = %.4f / %.4f / %.4f\n', rho_percentil(kMC,2.5), rho_percentil(kMC,50), rho_percentil(kMC,97.5));

%% 8. Cierre
% Se cierra el archivo y se muestra su contenido en pantalla.
fclose(fid);
type(fullfile(base, 'salida_estimar_rho.txt'));
