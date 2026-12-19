function x = lhsnorm(mu, sigma, n)
% Octave compatibility shim (added Dec 2026, not part of the original code).
% Latin hypercube sample of size n from a univariate normal N(mu, sigma^2),
% matching MATLAB's lhsnorm for scalar mu and sigma.
p = ((randperm(n)' - 1) + rand(n, 1)) / n;
x = mu + sigma * norminv(p);
end
