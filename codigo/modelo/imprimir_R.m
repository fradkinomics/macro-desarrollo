function imprimir_R(pr, etiqueta, R, phi0)
% IMPRIMIR_R  Una linea por especificacion con todo lo que pide la auditoria.
e = R.ee;  a = R.acop{end};
if strcmp(e.tipo, 'esquina'), sse = sprintf('esquina j=%d, r en [%.3f,%.3f]%%', e.j, 100*e.r_lo, 100*e.r_hi);
else, sse = sprintf('%s, %d iter', e.tipo, e.iter); end
pr('%s\n   EE sin crisis: %s; residuo ley %.1e; K %.6f; TFP %.7f; Y %.7f; r %.4f%%\n', etiqueta, sse, e.res_ley, e.K, e.tfp, e.y, 100*e.r);
for k = 1:numel(R.acop)
    b = R.acop{k};
    pr('   Acoplamiento (phi %.4f, %d pares, %d anios): primer cruce mediana %d, p95 %.0f, max %d; vuelve a subir en %d pares (dist. max posterior %.1e); ultimo anio sobre tol: max %d\n', b.phi, b.pares, b.Tac, b.mediana, b.p95, b.max, b.vuelve, b.dmax_post, b.max_ult);
end
pr('   Quema %d; M = %d\n', R.B, R.M);
f = R.fijo;
pr('   phi fijo %.4f: caida %.3f%%, perdida TFP %.3f%% (e.e. %.3f), Y %.3f%% (e.e. %.3f), r %.3f%%\n', phi0, 100*f.caida, 100*f.perd_tfp, 100*f.ee_tfp, 100*f.perd_y, 100*f.ee_y, 100*f.r_media);
if isnan(R.phi), pr('   phi recalibrado: el blanco no se alcanza ni con phi = 1 (caida max %.3f%%)\n', 100*R.o.caida); return; end
o = R.o;  u = R.fuera;
pr('   phi recalibrado %.6f: caida %.4f%% (error vs blanco %.1e pp), perdida TFP %.3f%% (e.e. %.3f), Y %.3f%% (e.e. %.3f), r %.3f%%\n', R.phi, 100*o.caida, 100*(o.caida - 0.0573), 100*o.perd_tfp, 100*o.ee_tfp, 100*o.perd_y, 100*o.ee_y, 100*o.r_media);
pr('   semilla independiente: caida %.3f%%, perdida TFP %.3f%% (e.e. %.3f), Y %.3f%%\n', 100*u.caida, 100*u.perd_tfp, 100*u.ee_tfp, 100*u.perd_y);
end
