%Question1: g = x1 - x2, failure when g < 0
rng(1);                              % same random numbers on every run
nsamples = 1e6;                      % was 20, too few to estimate pf
x1 = normrnd(120,20,nsamples,1);
x2 = normrnd(100,10,nsamples,1);

y  = x1 - x2;                        % all samples at once, no loop needed
I  = sum(y < 0);                     % number of failures
pf = I/nsamples;
pf_exact = normcdf(-(120-100)/sqrt(20^2+10^2));  % closed form for this case

fprintf('failures = %d of %d\n', I, nsamples);
fprintf('pf (Monte Carlo) = %.4f\n', pf);
fprintf('pf (exact)       = %.4f\n', pf_exact);
histogram(y); xlabel('g = x1 - x2'); ylabel('samples');
