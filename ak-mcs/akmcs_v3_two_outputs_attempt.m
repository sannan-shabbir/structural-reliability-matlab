%Currently error in code because Y is a matrix and not a column vector.
%Dacefit does not fit two different output function under one surrogate
%model, hence moving to a MTGP model (multi-task Gaussian Process) instead
%of fitting two seperate surrogate models.

clc; clear; close

%% Initialize variables and set parameters

testing_sample_size = 1e6;
lhs_samples = 7;
mean_squared_error = zeros(testing_sample_size, 1);
predicted_values = zeros(testing_sample_size, 1);
Uval = 0;
iteration = 0;
max_iterations = 1e4; % maximum number of iterations for testing
training_samples=zeros(max_iterations+lhs_samples,2);
Y=zeros(max_iterations+lhs_samples,2);

%% Train the surrogate model

training_samples = [lhsnorm(120, 20, lhs_samples), lhsnorm(100, 10, lhs_samples)];
[Y1,Y2] = output_function(training_samples(:,1), training_samples(:,2));
Y=[Y1,Y2]; %Y is the output of training data
[dmodel, perf] = dacefit(training_samples, Y, @regpoly0, @corrgauss, [10, 10], [0.001, 0.001], [100, 100]); %Enter Y1 for first task and Y2 for second task

%% Test the surrogate model

while Uval < 2 && iteration < max_iterations
    iteration = iteration + 1;
    
    % Generate normal samples
    normal_array = [normrnd(120, 20, testing_sample_size, 1), normrnd(100, 10, testing_sample_size, 1)];

    % Compute predicted value and MSE for each sample
    [predicted_values, mean_squared_error] = predictor(normal_array, dmodel);

    % Compute U function input and additional test data
    U = abs(predicted_values ./ mean_squared_error);
    [Uval, index] = min(U);
    additional_test_data = normal_array(index, :);

    % Concatenate data and retrain the surrogate model
    [y1,y2] = output_function(additional_test_data(1),additional_test_data(2));
    y=[y1,y2]; %y is output of testing data
    training_samples = [training_samples; additional_test_data];
    Y = [Y; y];
    [dmodel, perf] = dacefit(training_samples, Y, @regpoly0, @corrgauss, [10, 10], [0.001, 0.001], [100, 100]);
end

%% Compute probability of failure (pf)

c = sum(predicted_values < 0, 'all');
pf = c / testing_sample_size;
display(pf);