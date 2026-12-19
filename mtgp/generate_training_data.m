%Generating training data
function [training_output,training_input] = generate_training_data(lhs_samples)

training_input = [lhsnorm(120, 20, lhs_samples), lhsnorm(100, 10, lhs_samples)];
[Y1, Y2] = output_function(training_input(:, 1), training_input(:, 2));
training_output = [Y1; Y2];
