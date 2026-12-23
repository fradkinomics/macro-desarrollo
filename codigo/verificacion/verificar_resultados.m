function ok = verificar_resultados(origen)
% VERIFICAR_RESULTADOS  Compara los .mat de la carpeta de trabajo con los de resultados/originales
%   (corridas definitivas en MATLAB R2021a) y con las cifras publicadas en el paper.
%   Escribe verificacion.txt. Tolerancia contra los originales: 1e-6 en terminos absolutos.
L = @(f) deal_par(load(f), load(fullfile(origen, f)));
fid = fopen('verificacion.txt', 'w');  ok = true;
fprintf(fid, '%-44s %14s %14s %10s %s\n', 'Resultado', 'reproducido', 'original', 'dif.', '');
c = L('resultados_v3.mat');
cmp('phi', c{1}.phi, c{2}.phi);                       cmp('Perdida de TFP', c{1}.o.perd_tfp, c{2}.o.perd_tfp);
cmp('Error estandar de la perdida de TFP', c{1}.o.ee_tfp, c{2}.o.ee_tfp);
cmp('Perdida de producto', c{1}.o.perd_y, c{2}.o.perd_y);   cmp('Tasa real con crisis', c{1}.o.r_media, c{2}.o.r_media);
cmp('Caida en episodios 2001-03', c{1}.o.caida, c{2}.o.caida);   cmp('TFP sin crisis', c{1}.tfp_ss, c{2}.tfp_ss);
cmp('Quema (anios)', c{1}.B, c{2}.B);                 cmp('Economias', c{1}.M, c{2}.M);
cmp('Perdida de TFP, semilla independiente', c{1}.of.perd_tfp, c{2}.of.perd_tfp);
cmp('Estado estacionario W (norma 1 de la dif.)', sum(abs(c{1}.Wst - c{2}.Wst))/sum(c{2}.Wst), 0);
cmp('Ejercicio ilustrativo (max. dif., %)', max(max(abs(c{1}.tab - c{2}.tab))), 0);
c = L('resultados_sens_rho_v3.mat');
cmp('Sensibilidad a rho: numero de filas', size(c{1}.res, 1), size(c{2}.res, 1));
if isequal(size(c{1}.res), size(c{2}.res)), cmp('Sensibilidad a rho (max. dif. de la tabla)', max(max(abs(c{1}.res - c{2}.res))), 0); end
a = L('resultados_robustez_sigma_v2.mat');  b = L('resultados_robustez_sigma_v3.mat');
for k = 1:3
    n = sprintf('sigma %.4f: ', a{2}.sigs(k));
    cmp([n 'phi'], a{1}.RS{k}.phi, a{2}.RS{k}.phi);  cmp([n 'TFP, phi recal.'], a{1}.RS{k}.o.perd_tfp, a{2}.RS{k}.o.perd_tfp);
    cmp([n 'TFP, phi fijo'], b{1}.F{k}.perd_tfp, b{2}.F{k}.perd_tfp);
end
a = L('resultados_bks_estacionario.mat');  b = L('resultados_bks_v3.mat');
cmp('BKS: phi', a{1}.R.phi, a{2}.R.phi);  cmp('BKS: TFP, phi recal.', a{1}.R.o.perd_tfp, a{2}.R.o.perd_tfp);  cmp('BKS: TFP, phi fijo', b{1}.f.perd_tfp, b{2}.f.perd_tfp);
% Trayectoria: compara el texto de la salida
t1 = fileread('salida_trayectoria_v3.txt');  t2 = fileread(fullfile(origen, 'salida_trayectoria_v3.txt'));
cmp('Trayectoria historica (0 = texto identico)', double(~strcmp(strrep(t1, char(13), ''), strrep(t2, char(13), ''))), 0);
fprintf(fid, '\nCifras del paper\n');
c = load('resultados_v3.mat');  x = load('resultados_complementarios.mat');
pub('phi = 0,419499', c.phi, 0.419499, 5e-7);          pub('Perdida de TFP 2,99%', 100*c.o.perd_tfp, 2.99, 0.005);
pub('Perdida de producto 5,42%', 100*c.o.perd_y, 5.42, 0.0051);  pub('TFP sin crisis 55,5%', 100*c.tfp_ss, 55.5, 0.05);
pub('TFP con crisis 53,8%', 100*x.tfp_cr, 53.8, 0.05);  pub('TFP, riqueza sin relacion con z 37,1%', 100*x.tfp_g, 37.1, 0.05);
pub('z_hat/z_bar 0,07', x.coc(1), 0.07, 0.005);         pub('z_hat/z_bar 0,32 (sigma 0,40)', x.coc(2), 0.32, 0.005);
pub('Deja de producir, minimo entre 12% y 13%', 100*min(x.x), 12.5, 0.5);  pub('Deja de producir, maximo entre 12% y 13%', 100*max(x.x), 12.5, 0.5);
if ok, m = 'VERIFICACION: TODO COINCIDE'; else, m = 'VERIFICACION: HAY DIFERENCIAS (ver lineas DIFIERE)'; end
fprintf(fid, '\n%s\n', m);  fclose(fid);  fprintf('%s', fileread('verificacion.txt'));
    function cmp(n, r, o)
        bien = abs(r - o) <= 1e-6;  ok = ok && bien;
        fprintf(fid, '%-44s %14.8f %14.8f %10.1e %s\n', n, r, o, r - o, marca(bien));
    end
    function pub(n, r, o, tol)
        bien = abs(r - o) <= tol;  ok = ok && bien;
        fprintf(fid, '%-44s %14.6f %14.6f %10s %s\n', n, r, o, '', marca(bien));
    end
end
function s = marca(b)
if b, s = 'OK'; else, s = 'DIFIERE'; end
end
function c = deal_par(a, b)
c = {a, b};
end
