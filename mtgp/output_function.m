function [Y1,Y2] = output_function(x1, x2)
% lhs_diff returns the difference between two LHS samples
% x1 and x2 are two LHS samples of the same size
% Y1 and Y2 are output vector of the same row length as x1 and x2

Y1 = x1 - x2;
Y2 =2*x1-2.5*x2;


end