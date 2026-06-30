% 187 12本
% 188 8本
% 190 4本

% 191 12本
% 192 8本
% 193 4本



% fnamewav2=strcat(foldername,strcat(['260108_0193.wav']));
% load(strcat(fnamewav2,'_0_1Hz','.mat'))

fnamecell={...
    strcat(foldername,strcat(['260108_0187.wav'])),
    strcat(foldername,strcat(['260108_0188.wav'])),
    strcat(foldername,strcat(['260108_0190.wav'])),
    strcat(foldername,strcat(['260108_0191.wav'])),
    strcat(foldername,strcat(['260108_0192.wav'])),
    strcat(foldername,strcat(['260108_0193.wav']))}
    

for L=1:6
    fnamewav2=fnamecell{L};
    load(strcat(fnamewav2,'_0_1Hz','.mat'))
    figure;plot(((fs/2)^2*100)^(-.5)*(kiroku(:,1).^.5),'.-')
hold on;
plot(kiroku(:,2),'.-')
axis([xlim(gca) 0 2e-10])
end

figure;
hold on;
for L=1:6
    fnamewav2=fnamecell{L};
    load(strcat(fnamewav2,'_0_1Hz','.mat'))
    plot(((fs/2)^2*100)^(-.5)*(kiroku(:,1).^.5),'.-')
axis([xlim(gca) 0 2e-10])
end
