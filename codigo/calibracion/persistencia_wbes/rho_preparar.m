function P = rho_preparar(M, opc)
% RHO_PREPARAR  Arma x = log(VA/k) por firma y ronda, lo corrige por celda y lo recorta.
% M: columnas [panelid year a0 d2 n2e n7a d1a2 a4b _2017_a20y wmedian].
% opc.por_sector: true -> celda = ronda x anio fiscal x sector 2 digitos;
%                 false -> celda = ronda x anio fiscal (robustez b).
% opc.recorte:    true -> saca el 1% inferior y superior de x corregido por ronda.
% opc.min_celda:  celdas con menos firmas se agrupan en "resto de manufactura".
anios = [2006 2010 2017];
n = size(M, 1);
P.panelid = M(:,1);  P.w = M(:,10);
P.ronda = zeros(n,1);
for r = 1:3, P.ronda(M(:,2) == anios(r)) = r; end

% Filtros en el orden acordado; cada paso exige los anteriores.
% (NaN > 0 da falso, asi que los faltantes caen solos.)
d2 = M(:,4); n2e = M(:,5); k = M(:,6); VA = d2 - n2e;
f = false(n, 5);
f(:,1) = M(:,3) == 1 & P.ronda > 0;   % manufactura
f(:,2) = f(:,1) & d2 > 0;
f(:,3) = f(:,2) & n2e > 0;
f(:,4) = f(:,3) & VA > 0;
f(:,5) = f(:,4) & k > 0;
P.valida = f(:,5);
P.x = NaN(n,1);  P.x(P.valida) = log(VA(P.valida) ./ k(P.valida));

% Anio fiscal: el de la pregunta "ultimo anio fiscal" de cada ronda.
P.fy = NaN(n,1);
P.fy(P.ronda == 1) = 2005;  P.fy(P.ronda == 2) = 2009;
a20 = M(:,9);
s3 = P.ronda == 3;
P.fy(s3) = a20(s3);
P.fy_imputado = s3 & isnan(a20);
P.fy(P.fy_imputado) = 2016;

% Sector ISIC Rev. 3.1 a 2 digitos: d1a2 (producto principal, 4 digitos) del
% anio de cada ronda; si falta o es codigo negativo (-9 = no sabe), a4b.
d1 = M(:,7);
P.sec = floor(d1 / 100);
P.sec_de_a4b = ~(d1 > 0);
P.sec(P.sec_de_a4b) = M(P.sec_de_a4b, 8);

% Correccion por celda: se resta a x el promedio de su celda, calculado con
% TODAS las firmas validas de la ronda (antes del recorte).
if opc.por_sector, celda_sec = P.sec; else, celda_sec = zeros(n,1); end
P.celda = NaN(n,1);  P.en_resto = false(n,1);
P.xd = NaN(n,1);
P.info_celdas = zeros(0, 5);   % [ronda fy n_celdas_propias n_firmas_resto n_firmas_total]
for r = 1:3
  fys = unique(P.fy(P.valida & P.ronda == r))';
  for a = fys
    g = find(P.valida & P.ronda == r & P.fy == a);
    secs = unique(celda_sec(g))';
    propias = 0;
    for s = secs
      gs = g(celda_sec(g) == s);
      if numel(gs) >= opc.min_celda
        propias = propias + 1;
        P.xd(gs) = P.x(gs) - mean(P.x(gs));
      else
        P.en_resto(gs) = true;
      end
    end
    gr = g(P.en_resto(g));
    if ~isempty(gr), P.xd(gr) = P.x(gr) - mean(P.x(gr)); end
    P.info_celdas(end+1, :) = [r a propias numel(gr) numel(g)];
  end
end

% Recorte: dentro de cada ronda se ordena x corregido y se sacan
% floor(0.01*N) firmas de cada punta (N = firmas validas de la ronda).
P.keep = P.valida;
P.n_recorte = zeros(3,1);
if opc.recorte
  for r = 1:3
    g = find(P.valida & P.ronda == r);
    [~, o] = sort(P.xd(g));
    m = floor(0.01 * numel(g));
    P.n_recorte(r) = m;
    P.keep(g(o([1:m, end-m+1:end]))) = false;
  end
end

% Conteos por paso: filas = rondas; columnas = total ronda, manufactura,
% d2>0, n2e>0, VA>0, n7a>0, despues del recorte.
P.conteo = zeros(3, 7);
for r = 1:3
  s = P.ronda == r;
  P.conteo(r,:) = [sum(s) sum(f(s,:), 1) sum(P.keep(s))];
end
end
