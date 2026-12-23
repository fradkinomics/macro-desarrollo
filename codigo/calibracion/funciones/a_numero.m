function x = a_numero(v)
% A_NUMERO  Convierte una celda de planilla en numero; vacia o texto -> NaN.
if isnumeric(v) && ~isempty(v), x = double(v(1)); else, x = NaN; end
end
