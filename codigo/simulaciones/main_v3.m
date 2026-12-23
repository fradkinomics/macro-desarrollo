% MAIN_V3  Especificacion principal desde el 22/12: sigma = 0,40/alpha = 0,8772 (decision del
%   autor). Todos los parametros salen de cfg_principal.m. Las versiones anteriores
%   (main_estacionario.m, sigma = 0,40, y sus salidas) se conservan sin cambios.
%   La calibracion de phi para sigma = 0,8772 YA se corrio en Matlab con el procedimiento completo
%   (robustez_sigma_v2.m: acoplamiento, quema, regla de precision y biseccion; mismos parametros,
%   semillas y tolerancias que cfg_principal.m). Para no repetirla, este script carga phi, B y M de
%   resultados_robustez_sigma_v2.mat y verifica que se reproducen al evaluar una vez en ese phi.
%   Con recalibrar = true se repite el procedimiento completo desde cero.
%   Contenido: (1) estado estacionario sin crisis desde cinco condiciones iniciales y sus momentos;
%   (2) persistencia y desvio efectivos del proceso discretizado; (3) resultado principal,
%   momentos de la distribucion con crisis y chequeos (quema B vs 2B, semilla independiente,
%   frecuencias teoricas); (4) equilibrio periodico 1975-2023 con phi principal y recalibrado;
%   (5) ejercicio ilustrativo: una crisis como la de 2001-03 desde el estado estacionario.
clear; clc;
recalibrar = false;
salida = fopen('salida_main_v3.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
t0 = tic;
[par, lam, ep, q, cfg, pz] = cfg_principal();
[z, g, P] = grilla_moll(pz.rho, pz.sig, pz.n, pz.mlo, pz.mhi);  n = numel(z);
V = cfg.V;  hcal = cfg.hcal;
pr('PARAMETROS: alpha %.3f, delta %.4f, beta %.6f, lambda %.3f; rho %.2f, sigma %.8f (= 0,40/alpha); grilla %d tipos, %g sd abajo, barrera %.3f sd\n', ...
   par.alpha, par.delta, par.beta, lam, pz.rho, pz.sig, pz.n, pz.mlo, pz.mhi);
pr('   Episodios: s = [%s]; d = [%s]; q = %.4f; blanco %.2f%% (S-W 1997-2002, t a t+%d)\n\n', ...
   num2str(ep.s, '%.4g '), num2str(ep.d), q, 100*cfg.blanco, hcal);

% --- (1) Estado estacionario sin crisis --------------------------------------------------
W0s = [g, 0.2*g, 10*g, [1; zeros(n-1,1)], [zeros(n-1,1); 1]];
nom = {'uniforme, K = 1', 'uniforme, K = 0,2', 'uniforme, K = 10', 'todo en el tipo menos productivo', 'todo en el tipo mas productivo'};
pr('(1) ESTADO ESTACIONARIO SIN CRISIS (tolerancia %.0e)\n', cfg.tol_ee);
Wss = zeros(n, 5);
for c = 1:5
    [Wss(:,c), e] = ee_sin_crisis2(W0s(:,c), z, P, lam, par, cfg.tol_ee, cfg.maxit);
    pr('   %-34s %s, %5d iteraciones; K = %.6f; TFP = %.7f; r = %.4f%%\n', nom{c}, e.tipo, e.iter, e.K, e.tfp, 100*e.r);
    if c == 1, ee = e; end
end
Wst = Wss(:,1);  tfp_ss = ee.tfp;  y_ss = ee.y;
pr('   Maxima diferencia entre los cinco W*: %.1e\n', max(sum(abs(Wss - Wst), 1))/sum(Wst));
d0 = describir_ee(Wst, z, g, lam, par);
pr('   Momentos: K %.4f; Y %.4f; K/Y %.4f (blanco de beta 1,809); TFP %.4f; r %.3f%%; pi %.4f\n', d0.K, d0.Y, d0.KY, d0.tfp, 100*d0.r, d0.pi);
pr('   Producen: %.2f%% de la poblacion (tipo marginal = %d-esimo desde arriba, usa %.1f%% de su capacidad), con %.2f%% de la riqueza\n', ...
   100*d0.prod_pob, d0.j, 100*d0.frac_marginal, 100*d0.prod_riq);
pr('   10%% mas talentoso (masa exacta %.4f): %.2f%% de la riqueza\n\n', d0.top10_masa, 100*d0.top10_riq);

% --- (2) Proceso discretizado: persistencia y desvio efectivos -------------------------------
mz = momentos_efectivos(z, g, P, par.alpha);
pr('(2) PROCESO DE z EN LA GRILLA (bajo su distribucion estacionaria g)\n');
pr('   Persistencia efectiva de log z (= de log A): %.4f (teorica %.2f)\n', mz.rho_ef, pz.rho);
pr('   Desvio estacionario de log z: %.4f (sin truncar %.4f)\n', mz.sd_lz, pz.sig/sqrt(1 - pz.rho^2));
pr('   Desvio de las innovaciones de log A = alpha*log z: residuo de la proyeccion lineal %.4f; E[Var(log A''|z)]^(1/2) %.4f; teorico alpha*sigma = %.4f (ACDL: 0,40)\n\n', ...
   par.alpha*mz.sd_lz*sqrt(1 - mz.rho_ef^2), mz.sd_innov_A, par.alpha*pz.sig);

% --- (3) Resultado principal -------------------------------------------------------------------
if recalibrar
    R = procedimiento_completo(z, g, P, lam, par, ep, q, 0.7112678, cfg);
else
    S = load('resultados_robustez_sigma_v2.mat', 'RS', 'sigs');  R = S.RS{3};
    if abs(S.sigs(3) - pz.sig) > 1e-12, error('El .mat no corresponde a sigma = 0,40/alpha'); end
end
phi = R.phi;  B = R.B;  M = R.M;
if recalibrar, origen = 'esta corrida'; else, origen = 'robustez_sigma_v2.m, verificados abajo'; end
pr('(3) RESULTADO PRINCIPAL (phi, quema y M de %s)\n', origen);
for k = 1:numel(R.acop)
    b = R.acop{k};
    pr('   Acoplamiento (phi %.4f, %d pares): primer cruce max %d; vuelve a subir en %d pares\n', b.phi, b.pares, b.max, b.vuelve);
    if isfield(b, 'max_ult'), pr('      ultimo anio con distancia >= tol %.0e: max %d\n', cfg.tol_acop, b.max_ult); end
end
rng(cfg.semilla_cal, 'twister');  U1 = rand(B+V+hcal, M);  U2 = rand(B+V+hcal, M);
mascaras = [d0.mascara_prod, d0.mascara_top10];
s = simular_m3(Wst, z, g, P, lam, par, ep, q, phi, U1, U2, mascaras);
o = estadisticos(s, B, V, tfp_ss, y_ss, cfg.i2001, hcal);
pr('   Verificacion contra la calibracion guardada: perdida TFP %.6f%% vs %.6f%%; caida %.6f%% vs %.6f%%\n', 100*o.perd_tfp, 100*R.o.perd_tfp, 100*o.caida, 100*R.o.caida);
pr('   phi = %.6f; quema %d; %d economias de %d anios\n', phi, B, M, V);
pr('   Caida 2001-03 (t a t+2): %.4f%% (blanco %.2f%%; %d episodios); en diferencia logaritmica: %.4f\n', 100*o.caida, 100*cfg.blanco, o.n2001, -100*log(1 - o.caida));
pr('   Perdida de TFP:      %.3f%%  (e.e. %.3f pp; la regla e.e. < %.3f pp se aplica a este resultado, con phi recalibrado)\n', 100*o.perd_tfp, 100*o.ee_tfp, 100*cfg.ee_max);
pr('   Perdida de producto: %.3f%%  (e.e. %.3f pp)\n', 100*o.perd_y, 100*o.ee_y);
pr('   Tasa real: sin crisis %.3f%%, media con crisis %.3f%%\n', 100*ee.r, 100*o.r_media);
pr('   Frecuencias: inicios por anio %.4f (teorica q*(1-ocupacion) = 9/48 = %.4f); anios con golpe %.4f (teorica 21/48 = %.4f)\n', o.inicios_anio, 9/48, o.frac_anios, 21/48);
pc = prctile_simple(100*o.perd_m(:), [5 50 95]);
pr('   Perdida de TFP entre historias de 48 anios: p5 %.2f%%, mediana %.2f%%, p95 %.2f%%\n', pc);
v = (B+1):(B+V);  pp = s.part(v,:,1);  pt = s.part(v,:,2);
pr('   Distribucion con crisis (media en la ventana; p5-p95 entre economia-anio): riqueza de los tipos que producen a pleno en el EE %.2f%% [%.2f, %.2f] (EE %.2f%%);\n', ...
   100*mean(pp(:)), prctile_simple(100*pp(:), [5 95]), 100*sum(Wst(d0.mascara_prod))/sum(Wst));
pr('      riqueza del 10%% mas talentoso %.2f%% [%.2f, %.2f] (EE %.2f%%)\n', 100*mean(pt(:)), prctile_simple(100*pt(:), [5 95]), 100*d0.top10_riq);
% quema B contra 2B, desde la peor condicion inicial, mismas ventanas de calendario
rng(cfg.semilla_quema, 'twister');  Tq = 2*B + V;  U1q = rand(Tq, M);  U2q = rand(Tq, M);
peor = W0s(:,4);
s2 = simular_m(peor, z, g, P, lam, par, ep, q, phi, U1q, U2q);
s1 = simular_m(peor, z, g, P, lam, par, ep, q, phi, U1q(B+1:end,:), U2q(B+1:end,:));
m2 = mean(mean(s2.tfp(2*B+1:2*B+V,:)));  m1 = mean(mean(s1.tfp(B+1:B+V,:)));
pr('   Chequeo de quema (desde "todo en el tipo menos productivo", otra semilla): quema %d -> %.4f%%; quema %d -> %.4f%%\n', B, 100*(1 - m1/tfp_ss), 2*B, 100*(1 - m2/tfp_ss));
rng(cfg.semilla_fuera, 'twister');  U1f = rand(B+V+hcal, M);  U2f = rand(B+V+hcal, M);
of = estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, phi, U1f, U2f), B, V, tfp_ss, y_ss, cfg.i2001, hcal);
pr('   Semilla independiente: caida %.3f%%; perdida TFP %.3f%% (e.e. %.3f); producto %.3f%%\n\n', 100*of.caida, 100*of.perd_tfp, 100*of.ee_tfp, 100*of.perd_y);

% --- (4) Equilibrio periodico con la historia 1975-2023 ------------------------------------------
oc = ciclo_historico(Wst, z, g, P, lam, par, ep, phi, cfg.tol_ee, ep.anios_ini);
pr('(4) CICLO HISTORICO (1975-2023 repetido; punto fijo del mapa de un ciclo)\n');
pr('   phi principal %.4f: %d vueltas; perdida TFP %.3f%%; producto %.3f%%; caida 2001-03 %.2f%%\n', phi, oc.vueltas, 100*(1 - mean(oc.tfp)/tfp_ss), 100*(1 - mean(oc.y)/y_ss), 100*oc.caida2001);
fc = @(ph) struct('caida', getfield(ciclo_historico(Wst, z, g, P, lam, par, ep, ph, cfg.tol_ee, ep.anios_ini), 'caida2001'));
[phic, ~] = biseccion_phi(fc, cfg.blanco, cfg.nbis);
oc2 = ciclo_historico(Wst, z, g, P, lam, par, ep, phic, cfg.tol_ee, ep.anios_ini);
pr('   phi recalibrado dentro del ciclo %.4f: %d vueltas; perdida TFP %.3f%%; producto %.3f%%; caida 2001-03 %.2f%%\n\n', phic, oc2.vueltas, 100*(1 - mean(oc2.tfp)/tfp_ss), 100*(1 - mean(oc2.y)/y_ss), 100*oc2.caida2001);

% --- (5) Ejercicio ilustrativo: crisis 2001-03 desde el estado estacionario ---------------------
%   Convencion de la trayectoria: el anio t muestra la riqueza de comienzo de t; el golpe del anio
%   de crisis t se aplica al final de t-1. Anio 2000 = estado estacionario; golpes al final de
%   2000, 2001 y 2002, cada uno f = 1 - (1 - phi)^(1/3) (s = 1, d = 3). Redistribucion directa
%   de un golpe: (1/2)*sum|f*(g*K - W)|/K = parte de la riqueza que cambia de manos.
f = 1 - (1 - phi*ep.s(6))^(1/ep.d(6));
anios = (2000:2015)';  L = numel(anios);  W = Wst;  tab = zeros(L, 6);  redis = zeros(L,1);
for t = 1:L
    d = describir_ee(W, z, g, lam, par);
    tab(t,:) = [100*log(d.tfp/tfp_ss), 100*(d.tfp/tfp_ss - 1), 100*sum(W(d0.mascara_prod))/sum(W), 100*d.top10_riq, 100*d.r, 100*sum(abs(W - Wst*sum(W)/sum(Wst)))/(2*sum(W))];
    Wn = paso_m(W, z, P, lam, par);
    if anios(t) >= 2000 && anios(t) <= 2002
        redis(t) = 0.5*sum(abs(f*(g*sum(Wn) - Wn)))/sum(Wn);  Wn = (1 - f)*Wn + f*g*sum(Wn);
    end
    W = Wn;
end
pr('(5) EJERCICIO ILUSTRATIVO: crisis 2001-03 (phi %.4f, f anual %.4f) desde el estado estacionario sin crisis\n', phi, f);
pr('   anio | TFP: dif. log x100 | variacion %% | riqueza de los productores del EE %% | riqueza 10%% mas talentoso %% | r %% | distancia a W* (1/2 sum|w-w*|, %%) | redistribucion directa del golpe al final del anio %%\n');
for t = 1:L, pr('   %d | %7.3f | %7.3f | %6.2f | %6.2f | %7.3f | %6.2f | %5.2f\n', anios(t), tab(t,:), 100*redis(t)); end
pr('   Caida 2000-2002 (mismo t a t+2 que el blanco): %.4f%%; redistribucion directa acumulada en los tres golpes: %.2f%% de la riqueza\n', ...
   100*(1 - exp((tab(3,1) - tab(1,1))/100)), 100*sum(redis));
pr('   (redistribucion directa total si phi = 1 en un solo golpe: %.2f%% = distancia entre W* y g*K)\n\n', 100*0.5*sum(abs(g*sum(Wst) - Wst))/sum(Wst));

save('resultados_v3.mat', 'Wst', 'tfp_ss', 'y_ss', 'B', 'M', 'phi', 'o', 'of', 'phic', 'oc', 'oc2', 'tab', 'redis', 'd0', 'mz', 'pz');
pr('Tiempo total: %.0f segundos\n', toc(t0));
fclose(salida);
