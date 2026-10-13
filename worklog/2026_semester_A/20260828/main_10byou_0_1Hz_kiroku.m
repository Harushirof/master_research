% 3分データから10秒解析を20回して0.1Hzの値を記録
format compact
%fcを選択 %fc=12000 %fc=24000
fc=48000;
% No2とNo3のファイル名をひとつずつ入力 もちろんDRSになっていること
foldername='.\';
fnamewav2=strcat(foldername,strcat(['260828_1885.wav']));
fnamewav3=strcat(foldername,strcat(['260828_1885.wav']));
%
%foldername='.\2hour\';
%fnamewav2=strcat(foldername,strcat(['260303_0222.wav']));
%fnamewav3=strcat(foldername,strcat(['260303_0222.wav']));

%複数ファイル対応if 4箇所あり
multifile=(1==2);
if multifile
if not(exist('matome'))
        a1=audioread('.\90min\260311_0249.wav');
        a2=audioread('.\90min\260311_0250.wav');
        a3=audioread('.\90min\260311_0251.wav');
        a4=audioread('.\90min\260311_0252.wav');
        matome=[(a1(:,1)+a1(:,2))/2;
                (a2(:,1)+a2(:,2))/2;
                (a3(:,1)+a3(:,2))/2;
                (a4(:,1)+a4(:,2))/2;
                ];     
end
end

%
fs=192000;
Lgyou=0;

%複数ファイル対応if 4箇所あり
if not(multifile)

for Lrec=2:2 %Lrecはレコーダの番号 2 or 3
    if Lrec==2
        fnamewav=fnamewav2;
        a1=audioread(fnamewav);
        u_no2=(a1(:,1)+a1(:,2))/2;     
    else
        fnamewav=fnamewav3;
        a1=audioread(fnamewav);
        u_no3=(a1(:,1)+a1(:,2))/2;
%        a1=a1(16:end); % %%%%%%%%%%%%%%
     end
end
end %if
%複数ファイル対応if 4箇所あり
if multifile
    u_no2=matome;
end


for Lk=1:2 %Lkは測定範囲の中で何か所か選ぶ時使用
    for Lrec=2:2
    if Lrec==2
        u=u_no2;
    else
        u=u_no3;
    end

%解析範囲の指定
%startedge=100*fc+1+1*fc*(Lk-1);
%stopedge=startedge+1*fc-1;
%    [s1 s2]=edgecount2(u,startedge,stopedge,fc);%解析範囲
% 48kHzではこの関数がうまく動かない
% 10秒なので、20*fsとる　最初は50秒から

s1=fs*30+Lk*fs*10+1;s2=s1+20*fs;
nagasa=(s2-s1);
    feed=(nagasa)/4;
%少し広めの範囲をとってから解析
    t1=s1-nagasa-feed;t2=t1+3*nagasa+2*feed-1;
    w=[blackman_hor(feed) ones(1,3*nagasa) fliplr(blackman_hor(feed))]';
%    d=u((t1:t2)).^w; 2026/7/29発見のバグ
    d=u((t1:t2)).*w;
    d_bwl=bwlimit3(d,fc-6000,fc+6000,fs);
% なんだかんだで70秒ある
% 20秒に対して、nagasa10秒を両端につけて、5秒feedを両端につけてる
% 70秒のうち、30秒-40秒を解析
    [zcf,jitter_hirbert,fzc,fh]=zc_fun_while_fc(d_bwl,fc*30+1,fc*40,fc);
%    std(zcf)
fprintf('std(zcf)=%d \n',std(zcf))
Lgyou=Lgyou+1;
    C{Lgyou}=zcf;

sp=abs(fft(zcf)).^2;

kiroku(Lk,2*(Lrec-2)+1)=((fs/2)^2*100)^(-.5)*(sp(2).^.5);
kiroku(Lk,2*(Lrec-2)+2)=std(zcf)

sp_raw=fft(zcf);
sp_r_i(Lk,2*(Lrec-2)+1)=sp_raw(2);

end %for Lrec Lrecはレコーダの番号 2 or 3

figure;plot(zcf)

end %for Lk

if not(multifile)
save(strcat(fnamewav2,'_kiroku','_0_1Hz','.mat'),"kiroku","-v7.3","-nocompression")
save(strcat(fnamewav2,'_sp_r_i','_0_1Hz','.mat'),"sp_r_i","-v7.3","-nocompression")
save(strcat(fnamewav2,'_Chozon_10byou_',num2str(1),'.mat'),"C","-v7.3","-nocompression")
else
save(strcat('kiroku','_0_1Hz','.mat'),"kiroku","-v7.3","-nocompression")
save(strcat('sp_r_i','_0_1Hz','.mat'),"sp_r_i","-v7.3","-nocompression")
save(strcat('Chozon_10byou_',num2str(1),'.mat'),"C","-v7.3","-nocompression")
end

%figure;plot(kiroku(:,1),'.-')
%set(gca,'yscale','log');set(gca,'xscale','linear')
%figure;plot(kiroku(:,2),'.-')
%パーセバル確認
(std(zcf)^2)/(sum(sp))*((fs/2)^2*100);
(std(zcf))/(sum(sp))^.5*((fs/2)^2*100)^.5;
(std(zcf))/(sp(2))^.5*((fs/2)^2*100)^.5;

figure
 z2=C{2};plot(z2);hold on;
 z1=C{1};plot(z1)
 
figure;plot(abs(fft(z2)).^2)
hold on
plot(abs(fft(z1)).^2)
set(gca,'yscale','log');set(gca,'xscale','log')

figure
 z2=C{Lk};plot(z2);hold on;
 z1=C{Lk-1};plot(z1)

figure;plot(abs(fft(z2)).^2)
hold on
plot(abs(fft(z1)).^2)
set(gca,'yscale','log');set(gca,'xscale','log')