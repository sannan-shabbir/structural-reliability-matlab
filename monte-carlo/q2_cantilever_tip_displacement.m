%Question2
nsample = 100000;
D = 3;
E = 30*10^(6);
L = 100;
w = 2;
t = 4;
px = normrnd(500,100, nsample, 1);
py = normrnd(1000,100,nsample,1);
I = 0;
for i=1:nsample
    %y = D - (4*(L^3)/(E*w*t))*sqrt(square(py/t^2)+square(px/w^2));
    y = D - (4*(L^3)/(E*w*t))*sqrt(((py/t^2).^2)+((px/w^2).^2));
    if y(i) < 0
        I = I+1;
    end

end
disp(I)
pf = I/nsample
