% TABLAS_PAPER  Escribe tablas_paper.txt con las Tablas 1, 2 y 3 del paper a partir de los .mat de la
%   carpeta de trabajo. No simula nada.
clear;
fid = fopen('tablas_paper.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(fid, varargin{:})];
[par, lam, ep, q, ~, pz] = cfg_principal();
R = load('resultados_v3.mat');  C = load('resultados_complementarios.mat');
S = load('resultados_robustez_sigma_v2.mat');  F = load('resultados_robustez_sigma_v3.mat');
B = load('resultados_bks_estacionario.mat');  Bf = load('resultados_bks_v3.mat');  H = load('resultados_sens_rho_v3.mat', 'res');
pr('TABLA 1. Parametros\nalpha %.3f | delta %.4f | beta %.6f | lambda %.3f | rho %.2f | sigma %.6f | q %.2f | phi %.6f\n', ...
   par.alpha, par.delta, par.beta, lam, pz.rho, pz.sig, q, R.phi);
pr('\nTABLA 2. Episodios (perdidas: salida_comparar_calibracion.txt)\n inicio  d     s      f_i (%%)\n');
for k = 1:9, pr('  %d   %d   %.3f   %5.2f\n', ep.anios_ini(k), ep.d(k), ep.s(k), 100*C.fi(k)); end
pr('\nTABLA 3. Perdida de largo plazo (%%)\n%-26s | phi fijo: TFP  Producto | phi recal.  TFP  Producto  Tasa real\n', 'Especificacion');
fila = @(n, f, ph, o) pr('%-26s | %13.2f %9.2f | %9.4f %5.2f %9.2f %10.2f\n', n, 100*f.perd_tfp, 100*f.perd_y, ph, 100*o.perd_tfp, 100*o.perd_y, 100*o.r_media);
fila('Principal', R.o, R.phi, R.o);
for r = [0.75 0.85 0.97]
    i = find(abs(H.res(:,1) - r) < 1e-9);
    pr('%-26s | %13.2f %9.2f | %9.4f %5.2f %9.2f %10.2f\n', sprintf('Persistencia rho = %.2f', r), H.res(i, [6 7 8 10 12 13]));
end
fila('Dispersion sigma = 0.40', F.F{1}, S.RS{1}.phi, S.RS{1}.o);
fila('Dispersion sigma = 0.56', F.F{2}, S.RS{2}.phi, S.RS{2}.o);
fila('Proceso de BKS', Bf.f, B.R.phi, B.R.o);
fclose(fid);
