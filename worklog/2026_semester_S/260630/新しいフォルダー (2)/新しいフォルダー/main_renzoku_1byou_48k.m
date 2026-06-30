% 2024 1015 整理
format compact
%fcを選択 %fc=12000 %fc=24000
fc=48000
% No2とNo3のファイル名をひとつずつ入力 もちろんDRSになっていること
foldername='.\'
% LR使用か、Lのみか、注意
fnamewav2=strcat(foldername,strcat(['260212_0197.wav']));
fnamewav3=strcat(foldername,strcat('250626_0519.wav'));

%
     fs=192000;

Lgyou=0;
for Lrec=2:2 %Lrecはレコーダの番号 2 or 3
    if Lrec==2
        fnamewav=fnamewav2;
        a1=audioread(fnamewav);
        u_no2=(a1(:,1)+a1(:,2))/2;     
%        u_no2=(a1(:,1));     
    else
        fnamewav=fnamewav3;
        a1=audioread(fnamewav);
        u_no3=(a1(:,1)+a1(:,2))/2;
    end
end

for Lk=1:1 %Lkは測定範囲の中で何か所か選ぶ時使用
for Lrec=2:2
    if Lrec==2
        u=u_no2;
    else
        u=u_no3;
    end
%startedge stopedgeはZCでなく波の数のこと
%解析範囲の指定
%startedge=10*fc+1+1*fc*(Lk-1);
%stopedge=startedge+1*fc-1;
%    [s1 s2]=edgecount2(u,startedge,stopedge,fc);%解析範囲
% s2-s1 = 553023    ならいい
     s1=fs*10+Lk*fs*1;s2=s1+553023;
nagasa=(s2-s1+1);
    feed=nagasa/4;
%少し広めの範囲をとってから解析
    t1=s1-nagasa-feed;t2=s2+nagasa+feed;
    w=[blackman_hor(feed) ones(1,3*nagasa) fliplr(blackman_hor(feed))]';
    d=u((t1:t2)).^w;
%   d_bwl=bwlimit3(d,fc-10000,fc+10000,fs);
    d_bwl=bwlimit3(d,fc-6000,fc+6000,fs);

    
    %    d_bwl=bwlimit3(d,fc-1000,fc+1000,fs);
% 1秒の前後に1秒つけて、フェードを0.25秒ずつつける
% 1.25秒から2.25秒の解析
% 9.12秒あるので、4-5秒の解析に変更
    [zcf,jitter_hirbert,fzc,fh]=zc_fun_while_fc(d_bwl,fc*4+1,fc*5,fc);
    std(zcf)
    Lgyou=Lgyou+1;
    C{Lgyou}=zcf;
end %for Lrec Lrecはレコーダの番号 2 or 3
end %for Lk

%save(strcat('Chozon',num2str(L_file),'.mat'),"C","-v7.3","-nocompression")
save(strcat('Chozon_1byou',num2str(1),'.mat'),"C","-v7.3","-nocompression")
