function [li, ls] = rho_fisher(c, N)
% RHO_FISHER  IC 95% de una correlacion con la transformacion de Fisher:
% z = atanh(c) es aprox. normal con desvio 1/sqrt(N-3); se arma z +- 1.96/sqrt(N-3)
% y se vuelve con tanh.
z  = atanh(c);  se = 1 / sqrt(N - 3);
li = tanh(z - 1.959964 * se);
ls = tanh(z + 1.959964 * se);
end
