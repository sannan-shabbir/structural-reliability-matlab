clc; clear; close
% Initialize variables and set parameters
testing_sample_size = 1e6;
lhs_samples = 7;
MSE = zeros(testing_sample_size, 1);
P = zeros(testing_sample_size, 1);
normal_array1 = zeros(testing_sample_size, 1);
normal_array2 = zeros(testing_sample_size, 1);
Uval = 0;

% Train the surrogate model
S = [lhsnorm(120, 20, lhs_samples), lhsnorm(100, 10, lhs_samples)];
Y = output_function(S(:,1), S(:,2));
[dmodel, perf] = dacefit(S, Y, @regpoly0, @corrgauss, [10, 10], [0.001, 0.001], [100, 100]);

% Test the surrogate model
while Uval < 2
    % Generate normal samples
    normal_array = [normrnd(120, 20, testing_sample_size, 1), normrnd(100, 10, testing_sample_size, 1)];

    % Compute predicted value and MSE for each sample
    [P, MSE] = predictor(normal_array, dmodel);

    % Compute U function input and additional test data
    U = abs(P ./ MSE);
    [Uval, index] = min(U);
    additional_test_data = normal_array(index, :);

    % Concatenate data and retrain the surrogate model
    % y = output_function(additional_test_data(index,1),additional_test_data(index,2));
    y = output_function(additional_test_data(1),additional_test_data(2));
    S = [S; additional_test_data];
    Y = [Y; y];
    [dmodel, perf] = dacefit(S, Y, @regpoly0, @corrgauss, [10, 10], [0.001, 0.001], [100, 100]);
end

% Compute probability of failure (pf)
c = sum(P < 0, 'all');
pf = c / testing_sample_size;
display(pf);
