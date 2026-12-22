% AK-MCS for two failure modes, one Kriging surrogate per mode.
% Run from this folder. Needs the Statistics and Machine Learning Toolbox.
%
% One call of output_function gives both Y1 and Y2, so every new point
% improves both surrogates. The loop stops when both are sure about every
% sample (min U >= 2). The two surrogates share no information; sharing it
% was the idea behind the multi-task model in ../mtgp.
%
% Y1 = x1 - x2 and Y2 = 2*x1 - 2.5*x2 are simple test functions. Every
% sample that fails mode 1 also fails mode 2.
clc; clear; close all
rng(1);

N = 1e6;
lhs_samples = 7;
max_iterations = 200;

population = [normrnd(120, 20, N, 1), normrnd(100, 10, N, 1)];

% lhsnorm takes a variance, not a standard deviation
S = [lhsnorm(120, 20^2, lhs_samples), lhsnorm(100, 10^2, lhs_samples)];
[Y1, Y2] = output_function(S(:,1), S(:,2));
Y = [Y1, Y2];

used = false(N, 1);
converged = false;
P = zeros(N, 2);
U = zeros(N, 2);
for iteration = 0:max_iterations
    for k = 1:2
        model = fit_kriging(S, Y(:,k));
        [P(:,k), sd] = predict(model, population);
        U(:,k) = abs(P(:,k)) ./ sd;
    end

    Umin = min(U, [], 2);      % the less certain of the two modes, per sample
    Umin(used) = Inf;
    [Uval, index] = min(Umin); % one sample, not one per column
    if Uval >= 2
        converged = true;
        break
    end
    if iteration == max_iterations, break, end

    used(index) = true;
    x = population(index, :);
    [y1, y2] = output_function(x(1), x(2));
    S = [S; x];
    Y = [Y; y1, y2];
end

[T1, T2] = output_function(population(:,1), population(:,2));  % check only
fprintf('converged (min U >= 2): %d\n', converged);
fprintf('true-model calls:       %d\n', size(S,1));
fprintf('mode 1: pf AK-MCS %.4f, plain Monte Carlo %.4f\n', mean(P(:,1) < 0), mean(T1 < 0));
fprintf('mode 2: pf AK-MCS %.4f, plain Monte Carlo %.4f\n', mean(P(:,2) < 0), mean(T2 < 0));
