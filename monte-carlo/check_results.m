% Reproduces the Monte Carlo results quoted in the README (added Dec 2026).
% Runs in MATLAB or in GNU Octave with the statistics package.
if exist('OCTAVE_VERSION', 'builtin'), pkg load statistics; end
rand('seed', 1); randn('seed', 1);

% Q1: g = X1 - X2, X1 ~ N(120, 20^2), X2 ~ N(100, 10^2)
N  = 1e6;
g  = normrnd(120, 20, N, 1) - normrnd(100, 10, N, 1);
fprintf('Q1  Monte Carlo (1e6 samples): pf = %.4f\n', mean(g < 0));
fprintf('Q1  exact:                     pf = %.4f\n', normcdf(-20 / sqrt(20^2 + 10^2)));

% Q2: cantilever tip displacement, same model as q2_cantilever_tip_displacement.m
nsample = 1e5; D = 3; E = 30e6; L = 100; w = 2; t = 4;
px = normrnd(500, 100, nsample, 1);
py = normrnd(1000, 100, nsample, 1);
y  = D - (4 * L^3 / (E * w * t)) * sqrt((py / t^2).^2 + (px / w^2).^2);
fprintf('Q2  Monte Carlo (1e5 samples): pf = %.4f\n', mean(y < 0));
