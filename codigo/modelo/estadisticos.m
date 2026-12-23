function o = estadisticos(s, B, V, tfp_ss, y_ss, i2001, hcal)
% ESTADISTICOS  Momentos de M economias con quema B y ventana de V anios (B+1..B+V).
%   Perdida de TFP y de producto: 1 - E[x]/x_ss, con x_ss del estado estacionario
%   sin crisis (no tiene error de simulacion). Error estandar entre economias.
%   Caida 2001: promedio de 1 - tfp(t+hcal)/tfp(t) sobre los episodios 2001-03 que
%   empiezan dentro de la ventana (por eso se simulan hcal anios extra al final).
v = (B+1):(B+V);  M = size(s.tfp, 2);
mt = mean(s.tfp(v,:), 1);  my = mean(s.y(v,:), 1);
o.perd_tfp = 1 - mean(mt)/tfp_ss;   o.ee_tfp = std(mt)/sqrt(M)/tfp_ss;
o.perd_y   = 1 - mean(my)/y_ss;     o.ee_y   = std(my)/sqrt(M)/y_ss;
o.perd_m   = 1 - mt/tfp_ss;                        % perdida de cada historia de V anios
o.r_media  = mean(mean(s.r(v,:)));
[tt, mm] = find(s.ini(v,:) == i2001);  tt = tt + B;
idx = sub2ind(size(s.tfp), tt, mm);  idx2 = sub2ind(size(s.tfp), tt + hcal, mm);
o.caida = mean(1 - s.tfp(idx2)./s.tfp(idx));  o.n2001 = numel(tt);
ini = s.ini(v,:);  o.inicios_anio = nnz(ini)/numel(ini);
o.frac_anios = mean(mean(s.cri(v,:)));            % fraccion de anios con golpe
end
