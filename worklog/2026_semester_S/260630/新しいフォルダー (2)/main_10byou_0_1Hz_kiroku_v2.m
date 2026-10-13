format compact
fc=48000;                 % fc=12000 / 24000 も可
fs=192000;

foldername='.\';
fnamewav2=strcat(foldername,'260630_1710.wav');
fnamewav3=strcat(foldername,'260630_1710.wav');

multifile=false;          % 複数ファイルを結合して使う場合 true

%% === 入力（WAV → 平均）=====================================
if multifile
    if ~exist('matome','var')
        a1=audioread('.\90min\260311_0249.wav');
        a2=audioread('.\90min\260311_0250.wav');
        a3=audioread('.\90min\260311_0251.wav');
        a4=audioread('.\90min\260311_0252.wav');
        matome=[(a1(:,1)+a1(:,2))/2; (a2(:,1)+a2(:,2))/2; ...
                (a3(:,1)+a3(:,2))/2; (a4(:,1)+a4(:,2))/2];
    end
    u_no2=matome;
else
    a1=audioread(fnamewav2);
    u_no2=(a1(:,1)+a1(:,2))/2;
end

%% === 解析ループ ====================================================
C={};                     % ★ ジッタ(zcf)保存用セル（毎ループ蓄積）
Lgyou=0;
nLk=5;                    % 測定範囲を何か所みるか

for Lk=1:nLk
    for Lrec=2:2          % レコーダ番号（現状 2 のみ）
        if Lrec==2, u=u_no2; else, u=u_no3; end

        % 10秒解析窓（録音 30s目から、Lk ごとに 10s ずらす）
        s1=fs*30+Lk*fs*10+1;  s2=s1+20*fs;
        nagasa=s2-s1;  feed=nagasa/4;
        % 少し広めの範囲をとってから解析（両端に nagasa と feed を付ける）
        t1=s1-nagasa-feed;  t2=t1+3*nagasa+2*feed-1;

        % ★ データ長ガード（範囲外なら分かりやすく停止）
        if t1<1 || t2>numel(u)
            error(['解析範囲が WAV 長を超えています (Lk=%d): 必要 [%d..%d], WAV長=%d。' ...
                   ' 録音が短いか、s1/s2 の設定を見直すこと。'], Lk, t1, t2, numel(u));
        end

        w=[blackman_hor(feed) ones(1,3*nagasa) fliplr(blackman_hor(feed))]';
        d=u(t1:t2).*w;                            % ★ 窓掛け（乗算に修正）
        d_bwl=bwlimit3(d,fc-6000,fc+6000,fs);

        % 70秒のうち 30-40秒（=10秒）をゼロクロス/ヒルベルト解析
        [zcf,jitter_hirbert,fzc,fh]=zc_fun_while_fc(d_bwl,fc*30+1,fc*40,fc); %#ok<ASGLU>
        std(zcf)

        Lgyou=Lgyou+1;
        C{Lgyou}=zcf;                             % ★ 蓄積（復活）

        sp=abs(fft(zcf)).^2;
        kiroku(Lk,2*(Lrec-2)+1)=((fs/2)^2*100)^(-.5)*(sp(2).^.5); %#ok<SAGROW>
        kiroku(Lk,2*(Lrec-2)+2)=std(zcf)                          %#ok<SAGROW,NOPRT>

        sp_raw=fft(zcf);
        sp_r_i(Lk,2*(Lrec-2)+1)=sp_raw(2);                        %#ok<SAGROW>
    end
    figure;plot(zcf)
end

%% === 保存 =========================================================
if ~multifile
    save(strcat(fnamewav2,'_kiroku_0_1Hz.mat'),    "kiroku","-v7.3","-nocompression")
    save(strcat(fnamewav2,'_sp_r_i_0_1Hz.mat'),    "sp_r_i","-v7.3","-nocompression")
    save(strcat(fnamewav2,'_Chozon_10byou_1.mat'), "C",     "-v7.3","-nocompression")
else
    save('kiroku_0_1Hz.mat',    "kiroku","-v7.3","-nocompression")
    save('sp_r_i_0_1Hz.mat',    "sp_r_i","-v7.3","-nocompression")
    save('Chozon_10byou_1.mat', "C",     "-v7.3","-nocompression")
end

%% === パーセバル確認（参考・値は表示せず）===========================
(std(zcf)^2)/(sum(sp))*((fs/2)^2*100);          %#ok<VUNUS>
(std(zcf))/(sum(sp))^.5*((fs/2)^2*100)^.5;      %#ok<VUNUS>
(std(zcf))/(sp(2))^.5*((fs/2)^2*100)^.5;        %#ok<VUNUS>

%% === C の比較プロット（要素数を確認してから）=======================
if numel(C)>=2
    figure; plot(C{2}); hold on; plot(C{1});
    title('zcf: C\{2\} vs C\{1\}'); legend('C2','C1');
    figure; plot(abs(fft(C{2})).^2); hold on; plot(abs(fft(C{1})).^2);
    set(gca,'yscale','log'); set(gca,'xscale','log'); title('|FFT|^2: C\{2\} vs C\{1\}');

    figure; plot(C{end}); hold on; plot(C{end-1});
    title('zcf: C\{end\} vs C\{end-1\}'); legend('C end','C end-1');
    figure; plot(abs(fft(C{end})).^2); hold on; plot(abs(fft(C{end-1})).^2);
    set(gca,'yscale','log'); set(gca,'xscale','log'); title('|FFT|^2: C\{end\} vs C\{end-1\}');
end
