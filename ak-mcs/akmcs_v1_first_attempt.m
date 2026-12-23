% HISTORY, DOES NOT RUN: first draft from 2023, kept unchanged below.
% Use akmcs_v2_single_output.m instead.

%10e2 samples taken at the moment cause the program takes too long for
%testing
%Generating model %%LHS never in the pf range
training_sample_size=10e5;
testing_sample_Size=10e5;
lhs_samples=5;
lhs_sample_1=lhsnorm(120,20,lhs_samples);
lhs_sample_2=lhsnorm(100,10,lhs_samples);
S=[lhs_sample_1,lhs_sample_2];
Y=lhs_sample_1-lhs_sample_2;

while U<2

%Taking a sample from testing

normal_sample1=normrnd(120,20,testing_sample_Size);
normal_sample2=normrnd(100,10,testing_sample_Size);

for Q=1:training_sample_size
   [P(Q,1),~,MSE(Q,1)]=predictor([normal_sample1(Q,1),normal_sample2(Q,1)],dmodel);
end

normal_array=[normal_sample1,normal_sample2];

    
[dmodel, perf] = dacefit(normal_array,P,@regpoly0, @corrgauss, [10,10]);
normal_array1=zeros(training_sample_size,1);
normal_array2=zeros(training_sample_size,1);
P=zeros(training_sample_size,1);
MSE=zeros(training_sample_size,1);

%Finding U function input
U=(P./MSE);
index=find(U==(min(U)));
additional_test_data=[normal_array(index(1),1),normal_array(index(1),2)];

%concatenating data
y=normal_array(index(1),1)-normal_array(index(1),2);
S=[S;additional_test_data];
Y=[Y;y];

end

c=sum(Y<0,'all')

pf=(c/size(S,1));
display(pf)