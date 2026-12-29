function f=overs(vmoto,Nbai);
%オーバーサンプリング
vfft=fft(vmoto);Nmoto=size(vmoto)*[1 0]';Nretu=size(vmoto)*[0 1]';
vfft2=zeros(Nmoto*Nbai,Nretu)+i*zeros(Nmoto*Nbai,Nretu);
% N=10なら 1 2-5 6 7-10 N偶数なら2からN/2まで
vfft2(1,:)=vfft(1,:)/2;% DCは必要みたい あとで倍にするので半分入れる
vfft2(2:(Nmoto/2),:)=vfft(2:(Nmoto/2),:); %
vfft2((Nmoto/2)+1,:)=vfft((Nmoto/2)+1,:)/2;%これ必要？？あまり関係ない
f=Nbai*2*real(ifft(vfft2));
clear vfft;clear vfft2;
%

