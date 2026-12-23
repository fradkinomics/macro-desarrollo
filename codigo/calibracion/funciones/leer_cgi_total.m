function [anios, trim, total] = leer_cgi_total(archivo, hoja, es_octave)
% LEER_CGI_TOTAL  Lee la fila "Total general" de una hoja de serie_cgi_10_26.xls.
%   Devuelve, para cada anio con dato, los 4 trimestres (NaN si falta) y la
%   columna "Total" del anio que publica INDEC.
%   OJO (verificado en el informe tecnico cgi_10_266562BFDF4C.pdf, p. 5:
%   "los valores trimestrales estan anualizados"): cada trimestre ya esta
%   expresado a tasa anual, y la columna Total es el PROMEDIO de los 4
%   trimestres, no la suma. Para un cociente (alpha) da igual sumar o promediar;
%   para el nivel del VAB anual hay que promediar (sumar daria 4 veces el VAB).
%   Las columnas se ubican por el texto de los encabezados (fila de anios y
%   fila "1o trimestre ... Total"), no por posicion fija.
raw = leer_hoja(archivo, hoja, es_octave);
% fila de "Total general" (columna 2 del cuadro)
fila = find(cellfun(@(v) ischar(v) && strcmp(strtrim(v), 'Total general'), raw(:,2)), 1);
% fila de encabezado de anios: la primera que tiene un 2016 numerico
[fa, ~] = find(cellfun(@(v) isnumeric(v) && ~isempty(v) && isequal(v, 2016), raw), 1);
anios = [];  trim = zeros(0,4);  total = [];
for c = 1:size(raw,2)
  v = raw{fa, c};
  if isnumeric(v) && ~isempty(v) && ~isnan(v)
    a = v;
  elseif ischar(v) && numel(strtrim(v)) >= 4 && ~isnan(str2double(v(1:4)))
    a = str2double(v(1:4));                 % por ejemplo '2024 (3)'
  else
    continue
  end
  q = nan(1,4);
  for k = 1:4                               % 2026 trae solo 2 trimestres
    if c+k-1 <= size(raw,2), q(k) = a_numero(raw{fila, c+k-1}); end
  end
  % la columna "Total" esta 4 lugares a la derecha del 1er trimestre
  tt = NaN;
  if c+4 <= size(raw,2) && ischar(raw{fa+1, c+4}) && strcmp(strtrim(raw{fa+1, c+4}), 'Total')
    tt = a_numero(raw{fila, c+4});
  end
  anios(end+1,1) = a;  trim(end+1,:) = q;  total(end+1,1) = tt;
end
end
