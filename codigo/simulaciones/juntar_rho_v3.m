% JUNTAR_RHO_V3  Une las partes de sens_rho_v3.m (resultados_sens_rho_v3_*.mat), agrega rho = 0,90
%   (el principal, de resultados_robustez_sigma_v2.mat) y arma la tabla y la figura.
clear; clc;
salida = fopen('salida_sens_rho_v3.txt', 'w');
pr = @(varargin) [fprintf(varargin{:}); fprintf(salida, varargin{:})];
[par, lam, ep, q, cfg, pz] = cfg_principal();
S = load('resultados_robustez_sigma_v2.mat', 'RS');  Rp = S.RS{3};  phi0 = Rp.phi;
[z, g, P] = grilla_moll(pz.rho, pz.sig, pz.n, pz.mlo, pz.mhi);  mp = momentos_efectivos(z, g, P, par.alpha);
a = dir('resultados_sens_rho_v3_*.mat');
rr = 0.90;  RR = {Rp};  ME = {mp};
for k = 1:numel(a)
    X = load(a(k).name);  rr = [rr, X.rhos];  RR = [RR; X.RR(:)];  ME = [ME; X.ME(:)];
end
[rr, ii] = unique(rr);  RR = RR(ii);  ME = ME(ii);  nr = numel(rr);  res = nan(nr, 13);
pr('Sensibilidad a rho, sigma principal %.4f, varianza de largo plazo fija; phi fijo = %.6f\n', pz.sig, phi0);
pr(' rho  rho_ef  EE          quema  M    | phi fijo: caida / TFP / Y      | phi recal. / caida / TFP (e.e.) / Y | r recal. | sem. indep. TFP\n');
for k = 1:nr
    R = RR{k};  if abs(rr(k) - 0.90) < 1e-9, R.fijo = R.o; end
    if isnan(R.phi), o = struct('caida', NaN, 'perd_tfp', NaN, 'ee_tfp', NaN, 'perd_y', NaN, 'r_media', NaN); u = o;
    else, o = R.o; u = R.fuera; end
    res(k,:) = [rr(k), ME{k}.rho_ef, R.B, R.M, 100*R.fijo.caida, 100*R.fijo.perd_tfp, 100*R.fijo.perd_y, R.phi, 100*o.caida, 100*o.perd_tfp, 100*o.ee_tfp, 100*o.perd_y, 100*o.r_media];
    if strcmp(R.ee.tipo, 'esquina'), t = sprintf('esquina j%d', R.ee.j); else, t = sprintf('%s     ', R.ee.tipo(1:3)); end
    pr(' %.2f %.4f %-11s %4d %5d | %6.3f / %6.3f / %6.3f | %.4f / %.3f / %6.3f (%.3f) / %6.3f | %6.3f | %6.3f\n', rr(k), res(k,2), t, R.B, R.M, res(k,5:13), 100*u.perd_tfp);
end
save('resultados_sens_rho_v3.mat', 'res', 'RR', 'ME', 'rr', 'phi0');
if exist('OCTAVE_VERSION', 'builtin') == 0
    figure('visible', 'off');
    plot(res(:,1), res(:,6), '-o', 'Color', [0 0 0], 'LineWidth', 1.8, 'MarkerSize', 4); hold on;
    plot(res(:,1), res(:,10), '--s', 'Color', [0.84 0.37 0], 'LineWidth', 1.8, 'MarkerSize', 4);
    yl = ylim;  refs = [0.79 0.85 0.90];  etiq = {'WBES 0,79', 'Moll 0,85', 'Sudamerica 0,90'};
    for j = 1:3
        plot([refs(j) refs(j)], yl, ':', 'Color', [0.5 0.5 0.5]);
        text(refs(j), yl(2), [etiq{j} ' '], 'Rotation', 90, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8);
    end
    xlim([0.75 0.97]);  xlabel('Persistencia del talento \rho (autocorrelacion anual)');
    ylabel('Perdida de TFP por las crisis (%)');
    legend({sprintf('\\phi fijo (%.3f, calibrado con \\rho = 0,90)', phi0), '\phi recalibrado a 5,73% para cada \rho'}, 'Location', 'southeast');
    title(sprintf('Perdida de TFP segun la persistencia (\\sigma = %.3f con \\rho = 0,90)', pz.sig));
    print('-dpng', 'perdida_vs_rho_v3.png');
end
fclose(salida);
