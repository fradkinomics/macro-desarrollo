function run_all(modo)
% RUN_ALL  Reproduce los resultados de "Volver a empezar: crisis recurrentes, credito escaso y mala
%   asignacion del capital en la Argentina".
%     run_all('rapida')    (por defecto) toma phi, la quema y las robusteces ya calibradas de
%                          resultados/originales y vuelve a simular el resultado principal, la
%                          trayectoria, las filas con phi fijo, las tablas y las figuras.
%     run_all('completa')  no usa ningun archivo intermedio: rehace la calibracion externa desde los
%                          datos, la calibracion de phi, las robusteces y la grilla de rho.
%   Todo se escribe en resultados/reproduccion/<modo>/, que se vacia al empezar.
%   Al final compara con las corridas definitivas (verificacion.txt).
if nargin < 1, modo = 'rapida'; end
if ~any(strcmp(modo, {'rapida', 'completa'})), error('modo debe ser ''rapida'' o ''completa'''); end
raiz = fileparts(mfilename('fullpath'));
ant_path = path;  ant_dir = pwd;
restaurar = onCleanup(@() volver(ant_path, ant_dir)); %#ok<NASGU>
addpath(genpath(fullfile(raiz, 'codigo')));
orig = fullfile(raiz, 'resultados', 'originales');
sal  = fullfile(raiz, 'resultados', 'reproduccion', modo);
if exist(sal, 'dir'), rmdir(sal, 's'); end
mkdir(sal);  cd(sal);

calibracion = {'calib_alpha', 'calib_delta', 'calib_lambda', 'calib_perimetro', 'tamanio_crisis', ...
               'crisis_extendidas', 'crisis_ventana4', 'comparar_calibracion'};
finales = {'main_v3', 'trayectoria_v3', 'robustez_sigma_v3', 'bks_v3'};
cierre  = {'juntar_rho_v3', 'esquinas_v3', 'calculos_complementarios', 'tablas_paper'};
if strcmp(modo, 'completa')
    pasos = [calibracion, {'main_estacionario', 'robustez_sigma_v2', 'bks_estacionario'}, finales, {'sens_rho_grilla'}, cierre];
else
    pasos = [finales, cierre];
    usa = [{'resultados_robustez_sigma_v2.mat', 'resultados_bks_estacionario.mat'}, ...
           arrayfun(@(k) sprintf('resultados_sens_rho_v3_p%d.mat', k), 1:6, 'UniformOutput', false)];
    for k = 1:numel(usa), copyfile(fullfile(orig, usa{k}), sal); end
end
tiempos = zeros(1, numel(pasos));
for k = 1:numel(pasos)
    t0 = tic;  correr_aislado(pasos{k});  tiempos(k) = toc(t0);  close all;
    fprintf('\n[%d/%d] %s: %.0f segundos\n', k, numel(pasos), pasos{k}, tiempos(k));
end
ok = verificar_resultados(orig);
fid = fopen('registro_corrida.txt', 'w');
fprintf(fid, 'Modalidad: %s\nPrograma: %s\nFecha: %s\n\n', modo, version, datestr(now, 'yyyy-mm-dd HH:MM'));
for k = 1:numel(pasos), fprintf(fid, '%-28s %7.1f s\n', pasos{k}, tiempos(k)); end
fprintf(fid, '%-28s %7.1f s\n\nCoincide con los originales: %d\n', 'Total', sum(tiempos), ok);
fclose(fid);
fprintf('\nListo. Resultados en %s\n', fullfile('resultados', 'reproduccion', modo));
end

function volver(p, d)
path(p);  cd(d);
end
