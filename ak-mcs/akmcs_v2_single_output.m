% AK-MCS for one failure mode (Echard, Gayton and Lemaire, 2011).
% Run from this folder. Needs the Statistics and Machine Learning Toolbox.
%
% 1. Draw one Monte Carlo population and keep it.
% 2. Evaluate the true model at a few Latin hypercube points.
% 3. Fit a Kriging surrogate and predict the whole population.
% 4. U = |prediction| / standard deviation. A small U means the surrogate is
%    unsure whether that sample fails.
% 5. If min U < 2, evaluate the true model at that sample, refit, repeat.
% 6. pf = share of the population the surrogate predicts as failed.
clc; clear; close all
rng(1);

problems = {
  % name            limit state              means       std devs   population  start points
  'two-variable',   @(a,b) a - b,            [120 100],  [20 10],   1e6,        7
  'cantilever',     @cantilever_limit_state, [500 1000], [100 100], 1e5,        12
};
max_iterations = 200;

for p = 1:size(problems, 1)
    [name, g, mu, sigma, N, lhs_samples] = problems{p,:};

    % One fixed population for the whole run
    population = [normrnd(mu(1), sigma(1), N, 1), normrnd(mu(2), sigma(2), N, 1)];

    % Initial design. lhsnorm takes a variance, not a standard deviation.
    S = [lhsnorm(mu(1), sigma(1)^2, lhs_samples), lhsnorm(mu(2), sigma(2)^2, lhs_samples)];
    Y = g(S(:,1), S(:,2));

    used = false(N, 1);
    converged = false;
    for iteration = 0:max_iterations
        model = fit_kriging(S, Y);
        [P, sd] = predict(model, population);

        U = abs(P) ./ sd;              % sd = sqrt(MSE)
        U(used) = Inf;                 % do not pick the same sample twice
        [Uval, index] = min(U);
        if Uval >= 2
            converged = true;
            break
        end
        if iteration == max_iterations, break, end

        used(index) = true;
        x = population(index, :);
        S = [S; x];
        Y = [Y; g(x(1), x(2))];
    end

    pf     = mean(P < 0);
    pf_mcs = mean(g(population(:,1), population(:,2)) < 0);  % check only
    cov_pf = sqrt((1 - pf) / (pf * N));

    fprintf('\n%s\n', name);
    fprintf('  converged (min U >= 2):  %d\n', converged);
    fprintf('  true-model calls:        %d\n', size(S,1));
    fprintf('  pf, AK-MCS:              %.4f (sampling CoV %.3f)\n', pf, cov_pf);
    fprintf('  pf, plain Monte Carlo:   %.4f (%d calls, same samples)\n', pf_mcs, N);
end
