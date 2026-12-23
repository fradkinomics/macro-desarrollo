%% tamanio_crisis.m  Perdida de producto de 7 crisis argentinas (metodo Laeven-Valencia)
% Que hace: aplica a Argentina el calculo de "output loss" de Laeven y
% Valencia (WP 26/94, nota al pie 12, p. 19 impresa; nota 1/ de la hoja
% "Crisis Resolution and Outcomes" del Excel LV 2020) usando el PIB real de
% la PWT 11.0 (rgdpna, precios nacionales constantes):
%   1) tendencia = filtro HP (lambda = 100) sobre el log del PIB real en [T-20, T-1];
%   2) la tendencia se extrapola a [T, T+3] con la tasa de crecimiento de
%      tendencia de esa misma ventana;
%   3) perdida = suma en t = T..T+3 de (PIB tendencia - PIB efectivo)/PIB tendencia, en %.
% Reporta ademas s_i = perdida_i / perdida_2001 y compara con los valores
% publicados (1980: 58,2; 1989: 12,6; 2001: 71,0).
% Se corre con run_all.m. Sin toolboxes (HP programado a mano).
clear; clc;
dd = ruta_datos('procesados');

%% 1. Lectura del PIB real de la PWT 11.0
% Por que: rgdpna es el PIB real a precios nacionales constantes, la serie
% de la PWT pensada para tasas de crecimiento (equivalente a "real GDP" de LV).
% Resultado esperado: 74 observaciones, 1950-2023.
M = dlmread(fullfile(dd, 'PWT11_ARG_rgdpna.csv'), ',', 1, 0);
anio = M(:,1);  Y = M(:,2);  y = log(Y);
fprintf('PWT ARG rgdpna: %d obs, %d-%d\n', numel(anio), anio(1), anio(end));

%% 2. Episodios y parametros del metodo
% Por que: los 7 inicios pedidos (bancarios LV: 1980, 1989, 1995, 2001;
% cambiarios LV: 1975, 1987, 2013). lambda = 100 es el valor anual de LV.
T0  = [1975 1980 1987 1989 1995 2001 2013];
lam = 100;
pub = containers.Map({1980, 1989, 1995, 2001}, {58.1712348, 12.6299469, 0, 70.9741988});

%% 3. Filtro HP (sin toolbox)
% Por que: tau minimiza sum (y-tau)^2 + lambda*sum (Delta^2 tau)^2; la
% condicion de primer orden da (I + lambda D'D) tau = y, con D la matriz de
% segundas diferencias. Resultado esperado: tendencia suave dentro de la ventana.
hp = @(x, l) (speye(numel(x)) + l * (diff(speye(numel(x)), 2)' * diff(speye(numel(x)), 2))) \ x(:);

%% 4. Calculo por episodio
% Por que: para cada T se filtra [T-20, T-1], se extrapola la tendencia desde
% tau(T-1) con la tasa media de crecimiento de la tendencia en la ventana
% (variante principal, A) y, como chequeo de sensibilidad, con la tasa del
% ultimo anio de la ventana (B). Tambien se reporta la brecha en logs (C).
% Resultado esperado: perdidas positivas grandes en 1980-82 y 2001-02.
n = numel(T0);  LA = zeros(n,1); LB = LA; LC = LA; gA = LA; gB = LA;
brecha = zeros(n,4);
for i = 1:n
    T = T0(i);
    w = anio >= T-20 & anio <= T-1;
    tau = hp(y(w), lam);
    gA(i) = (tau(end) - tau(1)) / (numel(tau) - 1);   % crecimiento medio de tendencia
    gB(i) = tau(end) - tau(end-1);                    % crecimiento de tendencia en T-1
    h = (1:4)';                                       % t = T..T+3
    tA = tau(end) + gA(i)*h;  tB = tau(end) + gB(i)*h;
    yo = y(anio >= T & anio <= T+3);
    brecha(i,:) = 100 * (1 - exp(yo - tA))';
    LA(i) = sum(brecha(i,:));
    LB(i) = 100 * sum(1 - exp(yo - tB));
    LC(i) = 100 * sum(tA - yo);
end
sA = LA / LA(T0 == 2001);  sB = LB / LB(T0 == 2001);  sC = LC / LC(T0 == 2001);

%% 5. Superposiciones
% Por que: si dos ventanas [T, T+3] se pisan, los mismos anios de brecha
% cuentan en las dos crisis. Tambien se avisa si la ventana de tendencia
% [T-20, T-1] contiene anios de crisis previas (baja la tendencia).
txt = sprintf('Perdida de producto, metodo Laeven-Valencia, PIB real PWT 11.0 (rgdpna), Argentina\n');
txt = [txt sprintf('Tendencia: HP lambda=%d sobre log PIB en [T-20,T-1], extrapolada a [T,T+3]\n', lam)];
txt = [txt sprintf('A = crecimiento medio de tendencia en la ventana (principal); B = crecimiento de tendencia en T-1; C = A con brecha en logs\n\n')];
txt = [txt sprintf('%6s %8s %8s | %8s %8s %8s %8s | %8s %8s %8s | %6s %6s %6s | %8s\n', ...
      'T', 'gA(%)', 'gB(%)', 'b(T)', 'b(T+1)', 'b(T+2)', 'b(T+3)', 'Perd A', 'Perd B', 'Perd C', 's_A', 's_B', 's_C', 'LV publ.')];
for i = 1:n
    if isKey(pub, T0(i)), p = sprintf('%8.1f', pub(T0(i))); else, p = sprintf('%8s', '--'); end
    txt = [txt sprintf('%6d %8.2f %8.2f | %8.2f %8.2f %8.2f %8.2f | %8.1f %8.1f %8.1f | %6.3f %6.3f %6.3f | %s\n', ...
          T0(i), 100*gA(i), 100*gB(i), brecha(i,:), LA(i), LB(i), LC(i), sA(i), sB(i), sC(i), p)];
end
txt = [txt sprintf('\nb(t) = 100*(tendencia - PIB)/tendencia en cada anio (variante A). Perdida = suma de b(T..T+3).\n')];
txt = [txt sprintf('Promedio simple perdida A (1975,1980,1987,1989,1995,2013, sin 2001): %.1f\n', mean(LA(T0 ~= 2001)))];
txt = [txt sprintf('Promedio simple perdida A con negativos truncados en 0 (sin 2001): %.1f\n\n', mean(max(LA(T0 ~= 2001), 0)))];
for i = 1:n
    for j = i+1:n
        ini = max(T0(i), T0(j));  fin = min(T0(i), T0(j)) + 3;
        if ini <= fin
            txt = [txt sprintf('AVISO superposicion: [%d,%d] y [%d,%d] comparten %d-%d.\n', ...
                   T0(i), T0(i)+3, T0(j), T0(j)+3, ini, fin)];
        end
    end
end
for i = 1:n
    previas = T0(T0 < T0(i) & T0 + 3 >= T0(i) - 20);
    if ~isempty(previas)
        txt = [txt sprintf('Ventana de tendencia de %d ([%d,%d]) contiene anios de crisis de: %s\n', ...
               T0(i), T0(i)-20, T0(i)-1, num2str(previas))];
    end
end
fprintf('%s', txt);

%% 6. Guardado
% Por que: dejar la salida en texto para citarla y los numeros en .mat.
fid = fopen('salida_tamanio_crisis.txt', 'w');  fprintf(fid, '%s', txt);  fclose(fid);
save('tamanio_crisis.mat', 'T0', 'LA', 'LB', 'LC', 'sA', 'sB', 'sC', 'brecha', 'gA', 'gB');
