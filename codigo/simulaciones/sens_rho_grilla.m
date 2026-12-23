function sens_rho_grilla()
% SENS_RHO_GRILLA  Corre sens_rho_v3.m para los 22 valores de rho, en las mismas seis partes de la
%   corrida original. rho = 0,90 no se corre: es la especificacion principal, que juntar_rho_v3.m
%   agrega. Cada rho fija sus propias semillas, de modo que el reparto no altera los resultados.
partes = {[0.75 0.76 0.77 0.78], [0.79 0.80 0.81 0.82], [0.85 0.83 0.84 0.86], ...
          [0.87 0.88 0.89 0.91], [0.94 0.92 0.93], [0.95 0.97 0.96]};
for k = 1:numel(partes), una_parte(partes{k}, sprintf('p%d', k)); end
end
function una_parte(rhos, etiqueta) %#ok<INUSD>  las usa el script
eval('sens_rho_v3');
end
