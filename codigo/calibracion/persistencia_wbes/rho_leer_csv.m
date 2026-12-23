function M = rho_leer_csv(archivo, columnas)
% RHO_LEER_CSV  Lee un CSV de la WBES y devuelve solo las columnas pedidas.
% M(i,j) = valor numerico de la columna columnas{j} en la fila i (vacio o texto -> NaN).
% Por que asi: el CSV tiene columnas de texto entre comillas (algunas con comas
% adentro), asi que no sirve dlmread. Se lee linea por linea con fgetl y se
% parte respetando comillas; funciona igual en Matlab y en Octave.
fid = fopen(archivo, 'r');
if fid < 0, error('No pude abrir %s', archivo); end
enc = rho_partir_linea(fgetl(fid));
if ~isempty(enc{1}) && double(enc{1}(1)) > 127, enc{1} = enc{1}(2:end); end   % BOM, si lo hubiera
nc  = numel(columnas);
idx = zeros(1, nc);
for j = 1:nc
  k = find(strcmp(enc, columnas{j}));
  if numel(k) ~= 1, error('Columna %s: %d coincidencias en el encabezado', columnas{j}, numel(k)); end
  idx(j) = k;
end
filas = cell(5000, 1);  n = 0;
while true
  linea = fgetl(fid);
  if ~ischar(linea), break; end
  if isempty(linea), continue; end
  campos = rho_partir_linea(linea);
  if numel(campos) ~= numel(enc)
    fclose(fid);
    error('Fila %d: %d campos, el encabezado tiene %d', n+1, numel(campos), numel(enc));
  end
  n = n + 1;
  filas{n} = str2double(campos(idx));
end
fclose(fid);
M = cell2mat(filas(1:n));
end

function campos = rho_partir_linea(linea)
% Parte una linea CSV en campos. Sin comillas: split directo por comas (deja
% campos vacios). Con comillas: recorre caracter por caracter.
if isempty(strfind(linea, '"'))
  campos = regexp(linea, ',', 'split');
  return
end
campos = {};  actual = '';  dentro = false;  i = 1;  L = numel(linea);
while i <= L
  c = linea(i);
  if dentro
    if c == '"'
      if i < L && linea(i+1) == '"', actual(end+1) = '"'; i = i + 1;   % comilla escapada ""
      else, dentro = false; end
    else
      actual(end+1) = c;
    end
  else
    if c == '"', dentro = true;
    elseif c == ',', campos{end+1} = actual; actual = '';
    else, actual(end+1) = c; end
  end
  i = i + 1;
end
campos{end+1} = actual;
end
