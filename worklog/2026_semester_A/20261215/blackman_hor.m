function f=blackman_hor(N)
% Blackman 増える側　horizontal
%for t=1:(N/4)
%    f(l,1)=0.42-0.5*cos(4*pi*t/N)+0.08*cos(8*pi*t/N);
%end
%項数を4倍にするには
for l=1:N
    t=l/4;
    f(1,l)=0.42-0.5*cos(4*pi*t/N)+0.08*cos(8*pi*t/N);
end


    