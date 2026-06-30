wavname='260224_0204.wav';
[a fs]=audioread(wavname);
wavname='260224_1665.wav';
[b fs]=audioread(wavname);
b=b((1+15):end);
start=6.06*fs+1;
stop=start+0.01*fs-1;
ahani=(start):(stop);
plot(a(ahani))
hold on
%bhani=ahani+15;
bhani=ahani;
plot(b(bhani))
shg
