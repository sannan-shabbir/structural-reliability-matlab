function model = fit_kriging(S, Y)
% Kriging (Gaussian process) surrogate with a constant trend and a Gaussian
% correlation, the same choices as dacefit(..., @regpoly0, @corrgauss, ...).
% The data come from a formula with no noise, so the noise term is fixed
% very small.
s = std(Y);
model = fitrgp(S, Y, 'BasisFunction', 'constant', ...
    'KernelFunction', 'ardsquaredexponential', 'Standardize', true, ...
    'Sigma', 1e-4*s, 'ConstantSigma', true, 'SigmaLowerBound', 1e-6*s);
end
