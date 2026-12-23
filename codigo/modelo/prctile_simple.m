function p = prctile_simple(x, pc)
% PRCTILE_SIMPLE  Percentiles sin el Statistics Toolbox (interpolacion lineal).
x = sort(x(:));  nx = numel(x);
p = interp1(linspace(0, 100, nx), x, pc);
end
