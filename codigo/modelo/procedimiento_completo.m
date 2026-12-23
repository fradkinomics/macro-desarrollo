function R = procedimiento_completo(z, g, P, lam, par, ep, q, phi0, cfg)
% PROCEDIMIENTO_COMPLETO  El procedimiento de main_estacionario.m, empaquetado para usarlo en
%   las robusteces (BKS, sigma, rho) con el MISMO criterio que la especificacion principal:
%   (1) estado estacionario sin crisis con ee_sin_crisis2 (interior o de esquina);
%   (2) quema por acoplamiento (acoplamiento2.m): cfg.H historias x 5 condiciones iniciales,
%       cfg.Tac anios, tolerancia cfg.tol_acop; B = maximo, sobre todos los pares, del ultimo anio
%       con distancia >= tol (mas uno), redondeado a decenas; se repite al phi recalibrado
%       y se agranda B si hace falta;
%   (3) M economias de V anios, M creciendo de a 1000 hasta e.e.(perdida TFP) < cfg.ee_max;
%   (4) phi fijo (phi0) y phi recalibrado por biseccion al blanco;
%   (5) chequeo con una semilla independiente.
n = numel(z);  V = cfg.V;  hcal = cfg.hcal;
[Wst, R.ee] = ee_sin_crisis2(g, z, P, lam, par, cfg.tol_ee, cfg.maxit);
tfp_ss = R.ee.tfp;  y_ss = R.ee.y;
W0s = [g, 0.2*g, 10*g, [1; zeros(n-1,1)], [zeros(n-1,1); 1]];
M = cfg.M0;  phi = phi0;  B = 0;  R.acop = {};
for vuelta = 1:5
    rng(cfg.semilla_acop + vuelta, 'twister');  U1a = rand(cfg.Tac, cfg.H);  U2a = rand(cfg.Tac, cfg.H);
    [Bn, ra] = acoplamiento2(W0s, Wst, z, g, P, lam, par, ep, q, phi, U1a, U2a, cfg.tol_acop);
    R.acop{end+1} = struct('phi', phi, 'mediana', median(ra.anio(:)), 'p95', prctile_simple(ra.anio(:), 95), ...
                           'max', max(ra.anio(:)), 'vuelve', nnz(ra.vuelve), 'pares', numel(ra.anio), ...
                           'max_ult', max(ra.ult(:)), 'dmax_post', max(ra.dmax_post(:)), 'Tac', cfg.Tac);
    if Bn <= B && vuelta > 1, break; end
    B = 10*ceil(Bn/10);
    while true
        rng(cfg.semilla_cal, 'twister');  U1 = rand(B+V+hcal, M);  U2 = rand(B+V+hcal, M);
        f = @(ph) estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, ph, U1, U2), B, V, tfp_ss, y_ss, cfg.i2001, hcal);
        [phi, o] = biseccion_phi(f, cfg.blanco, cfg.nbis);
        if isnan(phi) || o.ee_tfp < cfg.ee_max, break; end
        M = M + 1000;
    end
    if isnan(phi), break; end
end
R.B = B;  R.M = M;  R.phi = phi;  R.o = o;
R.fijo = f(phi0);                                    % phi fijo en el valor principal
if ~isnan(phi)
    rng(cfg.semilla_fuera, 'twister');  U1f = rand(B+V+hcal, M);  U2f = rand(B+V+hcal, M);
    R.fuera = estadisticos(simular_m(Wst, z, g, P, lam, par, ep, q, phi, U1f, U2f), B, V, tfp_ss, y_ss, cfg.i2001, hcal);
end
end
