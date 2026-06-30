%load("J:\2026 0311 AK5574 double測定 その12\Chozon_10byou1.mat")
load(".\Chozon_10byou1_261.mat")
zcf1=C{10};
sp1=abs(fft(zcf1)).^2;
load(".\Chozon_10byou1_262.mat")
zcf2=C{10};
sp2=abs(fft(zcf2)).^2;
figure;plot(sp1,'.-');hold on
plot(sp2,'o-')
set(gca,'xscale','log');
set(gca,'yscale','log');
shg

