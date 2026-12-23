function p = ruta_datos(tipo)
% RUTA_DATOS  Carpeta datos/originales o datos/procesados del repositorio, relativa a este archivo.
p = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'datos', tipo);
end
