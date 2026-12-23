function g = cantilever_limit_state(px, py)
% Same beam as monte-carlo/q2_cantilever_tip_displacement.m. Failure: g < 0.
D = 3; E = 30e6; L = 100; w = 2; t = 4;
g = D - (4*L^3/(E*w*t)) * sqrt((py/t^2).^2 + (px/w^2).^2);
end
