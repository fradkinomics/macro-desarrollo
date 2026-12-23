function [anios, trim, nombre] = leer_cgi_fila(archivo, hoja, texto, es_octave)
% LEER_CGI_FILA  Como leer_cgi_total.m, pero para la fila cuyo nombre (columna 2
%   del cuadro) EMPIEZA con 'texto' (sin distinguir mayusculas). Se ubica por el
%   nombre, no por la letra. Devuelve los 4 trimestres de cada anio (NaN si
%   falta) y el nombre completo de la fila encontrada. Las celdas '///' (no
%   corresponde, por ejemplo excedente del sector publico) vuelven como NaN.
%   Recordar: los trimestres estan anualizados (anual = promedio).
raw = leer_hoja(archivo, hoja, es_octave);
n = numel(texto);
fila = find(cellfun(@(v) ischar(v) && strncmpi(strtrim(v), texto, n), raw(:,2)), 1);
if isempty(fila), error('No se encontro la fila "%s" en la hoja %s', texto, hoja); end
nombre = strtrim(raw{fila, 2});
[fa, ~] = find(cellfun(@(v) isnumeric(v) && ~isempty(v) && isequal(v, 2016), raw), 1);
anios = [];  trim = zeros(0,4);
for c = 1:size(raw,2)
  v = raw{fa, c};
  if isnumeric(v) && ~isempty(v) && ~isnan(v)
    a = v;
  elseif ischar(v) && numel(strtrim(v)) >= 4 && ~isnan(str2double(v(1:4)))
    a = str2double(v(1:4));
  else
    continue
  end
  q = nan(1,4);
  for k = 1:4
    if c+k-1 <= size(raw,2), q(k) = a_numero(raw{fila, c+k-1}); end
  end
  anios(end+1,1) = a;  trim(end+1,:) = q;
end
end
