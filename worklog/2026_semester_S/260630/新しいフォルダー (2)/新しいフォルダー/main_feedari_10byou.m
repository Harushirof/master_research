% 2024 1015 整理

format compact
%fcを選択
fc=12000
%fc=24000
%fc=48000

% No2とNo3のファイル名をひとつずつ入力 もちろんDRSになっていること
foldername='.\'

%
fnamewav2=strcat(foldername,strcat('241015_1125.wav'));
fnamewav3=strcat(foldername,strcat('241015_0183.wav'));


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

for Lrec=2:3
    if Lrec==2
        u=u_no2;
    else
        u=u_no3;
    end
    
a1=bwlimit3(u,fc-6000,fc+6000,fs);
%startedge stopedgeは波の数　zcの数ではない
startedge=fc*20;
stopedge=startedge+10*fc+1;
[zcf,jitter_hirbert,fzc,fh]=zc_fun_while_fc(a1,startedge,stopedge,fc);
std(zcf)

% セル配列に保存
    Lgyou=Lgyou+1;
    C{Lgyou}=zcf;
end %for Lrec Lrecはレコーダの番号 2 or 3

L_file=1;
save(strcat('C_feed_1byou',num2str(L_file),'.mat'),"C","-v7.3","-nocompression")
