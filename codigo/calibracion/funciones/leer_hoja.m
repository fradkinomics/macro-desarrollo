function raw = leer_hoja(archivo, hoja, es_octave)
% LEER_HOJA  Lee una hoja de planilla como arreglo de celdas (texto y numeros).
%   En Matlab usa readcell sin Excel (xlsread via Excel fallo con 0x800ADF21);
%   las celdas vacias vuelven como "missing" y se reemplazan por [] para que
%   el resto del codigo vea lo mismo que con xlsread. En Octave usa xlsread
%   (paquete io), cuya tercera salida ya es el arreglo de celdas crudo.
if es_octave
  [~, ~, raw] = xlsread(archivo, hoja);
else
  raw = readcell(archivo, 'Sheet', hoja, 'UseExcel', false);
  vacias = cellfun(@(v) isa(v, 'missing'), raw);
  raw(vacias) = {[]};
end
end
