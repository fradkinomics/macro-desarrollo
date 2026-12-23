function [phi, o] = biseccion_phi(f, blanco, nit)
% BISECCION_PHI  phi en [0,1] tal que la caida 2001-03 simulada iguala el blanco.
o = f(1);
if o.caida < blanco, phi = NaN; return; end
lo = 0;  hi = 1;
for it = 1:nit
    phi = (lo + hi)/2;  o = f(phi);
    if o.caida < blanco, lo = phi; else, hi = phi; end
end
phi = (lo + hi)/2;  o = f(phi);
end
