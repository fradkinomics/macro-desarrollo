function [z, g] = grilla_pareto(eta, n, qmax)
% GRILLA_PARETO  Discretiza una Pareto(1, eta) en n tipos equiprobables.
%   Corta la distribucion en el cuantil qmax (por ejemplo 0.999) y divide
%   el intervalo de probabilidad [0, qmax] en n tramos de igual masa.
%   Cada tipo es el punto medio (en z) de su tramo. g(i) = 1/n.
%   Ojo: la TFP "eficiente" del modelo es la del tipo mas alto, z(n), que
%   depende de qmax. Por eso se reportan perdidas relativas, no niveles.
q  = linspace(0, qmax, n+1)';          % bordes de los tramos en probabilidad
zb = (1 - q).^(-1/eta);                % bordes en z (inversa de la Pareto)
z  = 0.5*(zb(1:end-1) + zb(2:end));    % punto medio de cada tramo
g  = diff(q);  g = g/sum(g);           % masa de cada tipo (suma 1)
end
