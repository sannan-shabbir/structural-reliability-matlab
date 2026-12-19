%Question1
nsamples = 20;
x1 = normrnd(120,20,nsamples,1);
x2 = normrnd(100,10,nsamples,1);
%plot(x1, 'LineWidth',2)

I = 0;
for i=1:nsamples
    y = x1 - x2;

    if y(i) < 0 
        I = I+1; 
    end
    
end
disp(I);
mean(y);

pf = I/nsamples;
plot(y,'linewidth',2)