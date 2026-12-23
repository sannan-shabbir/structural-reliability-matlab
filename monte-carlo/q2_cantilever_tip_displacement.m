%Question2: cantilever beam, failure when the tip moves more than D
rng(1);                              % same random numbers on every run
nsample = 100000;
D = 3;                               % allowed tip displacement
E = 30*10^(6);                       % Young's modulus
L = 100;                             % length
w = 2;                               % width
t = 4;                               % thickness
px = normrnd(500,100, nsample, 1);
py = normrnd(1000,100,nsample,1);

% computed once for all samples (the old loop recomputed all of them
% on every pass)
y  = D - (4*(L^3)/(E*w*t))*sqrt(((py/t^2).^2)+((px/w^2).^2));
I  = sum(y < 0);
pf = I/nsample;

fprintf('failures = %d of %d\n', I, nsample);
fprintf('pf (Monte Carlo) = %.4f\n', pf);
