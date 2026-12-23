%%output_function.m calculates the output matrix [Y1,Y2]
clc; clear; close

% UNFINISHED AND UNTESTED (note added December 2026).
% Needs Edwin Bonilla's MTGP package, which is not in this repository.
% From reading the code: x and Y used in sections 4 and 5 are never defined,
% and it was never connected to the active-learning loop.
assert(exist('learn_mtgp', 'file') == 2, ...
    'Unfinished script: the MTGP package is not on the path. See README.')
 
        
PLOT_DATA       = 1; %code generates plot of the data
%% choice between covSEard and covSEiso
covfunc_x       = {'covSEiso'}; %covSEard (Squared Exponential Automatic Relevance Detection) automatically determines the relevance of each input value in calculating the output
                                %covSEiso (isometric squared exponential
                                %function. assumption: gaussian shape
                                %smooth and symmetric
M               = 2;    % Number of tasks
D               = 2;    % Dimensionality of input space
irank           = M;    % rank for Kf (1, ... M). irank=M -> Full rank
nx              = 2;
%% Initialize variables and set parameters

training_samples_size = 7;
%ytrain=zeros(max_iterations+lhs_samples,2);


%%ind_kf
for i=1:training_samples_size
    ind_kf_train(i,1)=1;
    ind_kf_train(i,2)=2;
end
ind_kf_train = reshape(ind_kf_train, [], 1);

%%ind_kx
for i=1:training_samples_size
    ind_kx_train(i,1)=i;
end
ind_kx_train=[ind_kx_train;ind_kx_train];
%% 1. Generating samples from true Model
%replace Y and training_samples
[ytrain,xtrain] = generate_training_data(training_samples_size);

%% 2. Assigns cell data for learning and prediction
%   x->             input variables (NxD)
%   y->             true output variables (NxM)
%   xtrain->        input variables for  training 
%   ytrain->        output values for training 
%   ind_kf_train->  id for matching ytrain with the respective task
%   ind_kx_train->  maps x and ytrain. Which row of x was used to get to the particular value of ytrain 
%   nx ->           number of unique input variables

data  = {covfunc_x, xtrain, ytrain, M, irank, nx, ind_kf_train, ind_kx_train};
%learn_mtgp takes data as input. Data is basically a cell array that holds variables of different data types for managment. Identified using curly braces.  
%% 3. Hyper-parameter learning
[logtheta_all, deriv_range] = init_mtgp_default(xtrain, covfunc_x, M, irank);
[logtheta_all, nl]           = learn_mtgp(logtheta_all, deriv_range, data);


%% 4. Making predictions at all points on all tasks
[ Ypred, Vpred ] = predict_mtgp_all_tasks(logtheta_all, data, x );


%% 5. Plotting the predictions
if (PLOT_DATA)
    plot_predictions(x,  Y, D, Ypred, Vpred, ind_kf_train, ind_kx_train);
    figure, plot(nl); title('Negative Marginal log-likelihood');
end