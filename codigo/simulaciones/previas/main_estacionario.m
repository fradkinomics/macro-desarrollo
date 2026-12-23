% MAIN_ESTACIONARIO  Estado estacionario y distribucion estacionaria del modelo principal.
%   Reemplaza la corrida unica de 5.500 anios (main_rep573.m) por:
%   (1) el estado estacionario sin crisis como punto fijo con criterio de convergencia;
%   (2) un test de acoplamiento con muchas historias de crisis y varias condiciones
%       iniciales, que determina el periodo de quema;
%   (3) M economias independientes de 48 anios (1975-2022), con M elegido por una regla
%       de precision (error estandar de la perdida de TFP < 0,025 pp);
%   (4) la recalibracion de phi al 5,73% (caida 2001-03 de S-W) con ese procedimiento;
%   (5) chequeos: quema B contra 2B, semilla fuera de la muestra de calibracion;
%   (6) robustez: equilibrio periodico con la secuencia historica de crisis.
%   Parametros y episodios identicos a main_rep573.m. Rutas relativas; semillas fijas.
clear; clc;
salida = fopen('salida_main_estacionario.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
t0 = tic;

% --- Parametros (los de main_rep573.m) -----------------------------------------------
par.alpha = 0.456;  par.delta = 0.0364;  Ky = 1.809;
par.beta  = Ky/(par.alpha + Ky*(1 - par.delta));
lam = 1.144;  rho = 0.90;  sig = 0.40;
[z, g, P] = grilla_moll(rho, sig, 80, 6, 1.645);
%          1975   1980-82 1987-88 1989-91 1995  2001-03 2013-15 2018-20 2022-23
ep.s = [0.405  0.671   0.350   0.225   0.103  1       0.446   0.942   0.04731663];
ep.d = [1      3       2       3       1      3       3       3       2         ];
anios_ini = [1975 1980 1987 1989 1995 2001 2013 2018 2022];
i2001 = 6;  hcal = 2;  blanco = 0.0573;
q = numel(ep.s)/(48 - (sum(ep.d) - numel(ep.s)));     % 9/36 = 0,25, igual que antes
V = 48;                       % largo de cada historia medida (1975-2022)
tol_ee = 1e-10;  tol_acop = 1e-8;  ee_max = 0.00025;  % 0,025 pp
semilla_cal = 20261222;  semilla_acop = 1975;  semilla_fuera = 2001;

% --- (1) Estado estacionario sin crisis -----------------------------------------------
% Cinco condiciones iniciales muy distintas; deben llevar todas al mismo W*.
n = numel(z);
W0s = [g, 0.2*g, 10*g, [1; zeros(n-1,1)], [zeros(n-1,1); 1]];
nom = {'uniforme, K = 1', 'uniforme, K = 0,2', 'uniforme, K = 10', ...
       'todo en el tipo menos productivo', 'todo en el tipo mas productivo'};
pr('(1) ESTADO ESTACIONARIO SIN CRISIS (tolerancia %.0e)\n', tol_ee);
Wss = zeros(n, 5);
for c = 1:5
    [Wss(:,c), it, tf, yy, rr] = ee_sin_crisis(W0s(:,c), z, P, lam, par, tol_ee, 100000);
    pr('   %-34s %4d iteraciones; K = %.6f; TFP = %.6f; r = %.4f%%\n', nom{c}, it, sum(Wss(:,c)), tf, 100*rr);
end
Wst = Wss(:,1);
[~, tfp_ss, y_ss, r_ss] = paso_m(Wst, z, P, lam, par);
pr('   Maxima diferencia entre los cinco W*: %.1e\n\n', max(sum(abs(Wss - Wst), 1))/sum(Wst));

% --- (2)-(4) Quema por acoplamiento, numero de economias y phi --------------------------
H = 200;  Tac = 400;  M = 2000;  phi = 0.717;  B = 0;
for vuelta = 1:5
    % (2) acoplamiento al phi vigente, con historias nuevas en cada vuelta
    rng(semilla_acop + vuelta, 'twister');
    U1a = rand(Tac, H);  U2a = rand(Tac, H);
    [Bn, ra] = acoplamiento(W0s, Wst, z, g, P, lam, par, ep, q, phi, U1a, U2a, tol_acop);
    pr('(2) Acoplamiento (phi = %.4f; %d historias x 5 condiciones iniciales; tol %.0e):\n', phi, H, tol_acop);
    pr('    anio en que la distancia cae debajo de tol: mediana %d, p95 %d, maximo %d; vuelve a subir en %d casos\n', ...
       median(ra.anio(:)), prctile_simple(ra.anio(:), 95), max(ra.anio(:)), nnz(ra.vuelve));
    if Bn <= B && vuelta > 1, pr('    La quema vigente (%d anios) alcanza: se detiene.\n\n', B); break; end
    B = 10*ceil(Bn/10);                                   % redondeo hacia arriba
    pr('    Quema elegida B = %d anios\n', B);
    % (3)-(4) phi con M economias y sorteos fijos (los mismos para todo phi)
    while true
        T = B + V + hcal;
        rng(semilla_cal, 'twister');  U1 = rand(T, M);  U2 = rand(T, M);
        f = @(ph) estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, ph, U1, U2), B, V, tfp_ss, y_ss, i2001, hcal);
        [phi, o] = biseccion_phi(f, blanco, 25);
        pr('(4) M = %d economias: phi = %.4f; caida 2001-03 = %.3f%% (%d episodios); perdida TFP = %.3f%% (e.e. %.3f pp)\n', ...
           M, phi, 100*o.caida, o.n2001, 100*o.perd_tfp, 100*o.ee_tfp);
        if o.ee_tfp < ee_max, break; end
        M = M + 1000;                                     % (3) regla de precision
    end
end

% --- (5) Resultados principales y chequeos ------------------------------------------------
pr('\nRESULTADO PRINCIPAL (quema %d, %d economias de %d anios, phi = %.4f)\n', B, M, V, phi);
pr('   Perdida de TFP:      %.3f%%  (e.e. %.3f pp)\n', 100*o.perd_tfp, 100*o.ee_tfp);
pr('   Perdida de producto: %.3f%%  (e.e. %.3f pp)\n', 100*o.perd_y, 100*o.ee_y);
pr('   Tasa real: sin crisis %.3f%%, media con crisis %.3f%%\n', 100*r_ss, 100*o.r_media);
pr('   Inicios de crisis por anio: %.4f (historico 9/48 = %.4f); fraccion de anios en crisis %.3f (historica 21/48 = %.3f)\n', o.inicios_anio, 9/48, o.frac_anios, 21/48);
pc = prctile_simple(100*o.perd_m(:), [5 50 95]);
pr('   Perdida de TFP entre historias de 48 anios: p5 %.2f%%, mediana %.2f%%, p95 %.2f%%\n', pc);

% (5a) quema B contra 2B: mismas ventanas de calendario, desde la peor condicion inicial
rng(semilla_cal + 1, 'twister');  Tq = 2*B + V;  U1q = rand(Tq, M);  U2q = rand(Tq, M);
peor = W0s(:,4);
s2 = simular_m(peor, z, g, P, lam, par, ep, q, phi, U1q, U2q);
s1 = simular_m(peor, z, g, P, lam, par, ep, q, phi, U1q(B+1:end,:), U2q(B+1:end,:));
m2 = mean(mean(s2.tfp(2*B+1:2*B+V,:)));  m1 = mean(mean(s1.tfp(B+1:B+V,:)));
pr('   Chequeo de quema (desde "todo en el tipo menos productivo"): perdida con quema %d = %.4f%%, con quema %d = %.4f%%\n', ...
   B, 100*(1 - m1/tfp_ss), 2*B, 100*(1 - m2/tfp_ss));
% (5b) semilla distinta de la de calibracion
rng(semilla_fuera, 'twister');  U1f = rand(B+V+hcal, M);  U2f = rand(B+V+hcal, M);
of = estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, phi, U1f, U2f), B, V, tfp_ss, y_ss, i2001, hcal);
pr('   Semilla fuera de la calibracion: caida 2001-03 = %.3f%%; perdida TFP = %.3f%% (e.e. %.3f pp); producto %.3f%%\n', ...
   100*of.caida, 100*of.perd_tfp, 100*of.ee_tfp, 100*of.perd_y);

% --- (6) Robustez: equilibrio periodico con la historia 1975-2023 -------------------------
oc = ciclo_historico(Wst, z, g, P, lam, par, ep, phi, tol_ee, anios_ini);
pr('\n(6) CICLO HISTORICO (1975-2023 repetido; punto fijo del mapa de un ciclo)\n');
pr('   Con phi principal %.4f: %d vueltas; perdida TFP %.3f%%; producto %.3f%%; caida 2001-03 %.2f%%\n', ...
   phi, oc.vueltas, 100*(1 - mean(oc.tfp)/tfp_ss), 100*(1 - mean(oc.y)/y_ss), 100*oc.caida2001);
fc = @(ph) struct('caida', getfield(ciclo_historico(Wst, z, g, P, lam, par, ep, ph, tol_ee, anios_ini), 'caida2001'));
[phic, ~] = biseccion_phi(fc, blanco, 25);
oc2 = ciclo_historico(Wst, z, g, P, lam, par, ep, phic, tol_ee, anios_ini);
pr('   Con phi recalibrado dentro del ciclo (%.4f): perdida TFP %.3f%%; producto %.3f%%; caida 2001-03 %.2f%%\n', ...
   phic, 100*(1 - mean(oc2.tfp)/tfp_ss), 100*(1 - mean(oc2.y)/y_ss), 100*oc2.caida2001);

save('resultados_estacionario.mat', 'Wst', 'tfp_ss', 'y_ss', 'B', 'M', 'phi', 'o', 'of', 'phic');
pr('\nTiempo total: %.0f segundos\n', toc(t0));
fclose(salida);
