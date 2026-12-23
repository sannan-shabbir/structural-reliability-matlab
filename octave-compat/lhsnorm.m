function x = lhsnorm(mu, v, n)
% Octave compatibility shim (added Dec 2026, not part of the original code).
% Latin hypercube sample of size n from a univariate normal N(mu, v),
% matching MATLAB's lhsnorm for scalar input: the second argument is a
% variance (corrected December 2026).
p = ((randperm(n)' - 1) + rand(n, 1)) / n;
x = mu + sqrt(v) * norminv(p);
end
