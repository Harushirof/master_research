% 2024 1015 整理

format compact
%fcを選択
fc=12000
%fc=24000
%fc=48000

% No2とNo3のファイル名をひとつずつ入力 もちろんDRSになっていること
foldername='.\'
fnamewav2=strcat(foldername,strcat(['250313_1177.wav']));
fnamewav3=strcat(foldername,strcat('250313_0221.wav'));

%
     fs=192000;

Lgyou=0;
for Lrec=2:3 %Lrecはレコーダの番号 2 or 3
    if Lrec==2
        fnamewav=fnamewav2;
        a1=audioread(fnamewav);
        u_no2=(a1(:,1)+a1(:,2))/2;     
    else
        fnamewav=fnamewav3;
        a1=audioread(fnamewav);
        u_no3=(a1(:,1)+a1(:,2))/2;
    end
end

for Lk=1:10 %Lkは測定範囲の中で何か所か選ぶ時使用
for Lrec=2:3
    if Lrec==2
        u=u_no2;
    else
        u=u_no3;
    end
%startedge stopedgeはZCでなく波の数のこと
%解析範囲の指定 100秒からとっている
startedge=100*fc+1+10*fc*(Lk-1);
stopedge=startedge+10*fc-1;
    [s1 s2]=edgecount2(u,startedge,stopedge,fc);%解析範囲
    nagasa=(s2-s1+1);
    feed=nagasa/4;
%少し広めの範囲をとってから解析
    t1=s1-nagasa-feed;t2=s2+nagasa+feed;
    w=[blackman_hor(feed) ones(1,3*nagasa) fliplr(blackman_hor(feed))]';
    d=u((t1:t2)).^w;
    d_bwl=bwlimit3(d,fc-6000,fc+6000,fs);
% 10秒の前後に10秒つけて、フェードを2.5秒ずつつける
% 12.5秒から22.5秒の解析
    [zcf,jitter_hirbert,fzc,fh]=zc_fun_while_fc(d_bwl,fc*12.5+1,fc*22.5,fc);
    std(zcf)
    Lgyou=Lgyou+1;
    C{Lgyou}=zcf;
end %for Lrec Lrecはレコーダの番号 2 or 3
end %for Lk

%save(strcat('Chozon',num2str(L_file),'.mat'),"C","-v7.3","-nocompression")
save(strcat('Chozon',num2str(1),'.mat'),"C","-v7.3","-nocompression")
