function [zcf,jitter_hirbert,fzc,fh]=zc_fun_while_fp(a1,startedge,stopedge,fc)

%1200秒測定して、300秒目から100秒使うイメージ
Ntrain=max(size(a1));

%50秒のうち、最初と最後の5秒はゼロ
%40秒間fc Hzで波があるので、波の数はfc*40=480000

% ゼロでなく、+ε、－εの高さで波を検出する　
% そうすると、上り、下がり、下がり、上り、の順で検出される
% 同じ点で２つ検出もあり

%NWAVES=12000*40;
NWAVES=fc*40;

thres_p=1/256/2;
thres_m=-thres_p;
tempsum=0;flag=0;
zctemp=zeros(NWAVES,1);

%count the number of waves
l=0;tempsum=0;flag_nami_in=false;flag_warning1=0;
while l<(Ntrain-1)
    l=l+1;
    p_inc=(a1(l,1)<=thres_p)&&(a1(l+1,1)>thres_p);
    p_dec=(a1(l,1)>=thres_p)&&(a1(l+1,1)<thres_p);
    m_dec=(a1(l,1)>=thres_m)&&(a1(l+1,1)<thres_m);
    m_inc=(a1(l,1)<=thres_m)&&(a1(l+1,1)>thres_m);
%fprintf('%d %d %d %d \n',p_inc,p_dec,m_inc,m_dec)
% p_inc, m_inc, flag_nami_inで8通り　以下4通りを選んで処理　他4通りは無視していい
%p_incのみ通過 flag_nami_inはどちらも
    if p_inc&&~m_inc
        flag_nami_in=true;
        edgep=l;
    end
%m_incのみ通過 flag_nami_in状態
    if ~p_inc&&m_inc&&flag_nami_in
        tempsum=tempsum+1;
        zctemp(tempsum)=edgep;
        flag_nami_in=false;
%24kHz改変 16->8
        sample_per_syuuki=192000/fc;
        if abs(l-edgep-sample_per_syuuki)>5
%            fprintf('warning abs(l-edgep-sample_per_syuuki)>5\n')
        end
        end
%同時にm_incとp_incを通過 flag_nami_in状態
    if p_inc&&m_inc&&flag_nami_in
        tempsum=tempsum+1;
        zctemp(tempsum)=edgep;
%24kHz改変
        sample_per_syuuki=192000/fc;
        if abs(l-edgep-sample_per_syuuki)>5
%            fprintf('warning abs(l-edgep-sample_per_syuuki)>5\n')
        end
        flag_nami_in=true;
        edgep=l;
    end
    %隣り合う波の位置（thres_pのincrimentで判定）が大きすぎる
    if (tempsum>=2)&&(zctemp(tempsum)-zctemp(tempsum-1)>18)&&(flag_warning1~=tempsum)
%          fprintf('warning:(zctemp(tempsum)-zctemp(tempsum-1)>18)\n zctemp(tempsum)=%d zctemp(tempsum-1)=%d tempsum=%d\n',zctemp(tempsum),zctemp(tempsum-1),tempsum);
        flag_warning1=tempsum;
    end %if
end %while

if tempsum>NWAVES
%	fprintf('warning: tempsum>NWAVES \n');
%    fprintf('number of waves = %d \n',NWAVES);
%    fprintf('tempsum = %d \n',tempsum);
    for l=(NWAVES+1):tempsum
%        fprintf('warning: tempsum>NWAVES  tempsum=%d, zctemp(tempsum)=%d\n',l,zctemp(l,1))
    end
end

if abs(tempsum -NWAVES)>5
%	fprintf('warning: number of waves does not match.  \n');
%    fprintf('number of waves = %d \n',NWAVES);
%    fprintf('tempsum = %d \n',tempsum);
%    fprintf('first 5 points\n');
    for l=1:5
%         fprintf('zctemp(%d)=%d\n',l,zctemp(l,1))
    end
%    fprintf('last 5 points\n');
    for l=(tempsum-4):tempsum
%      fprintf('zctemp(%d)=%d\n',l,zctemp(l,1))
    end
end

fprintf('max = %d, min = %d \n',max(a1),min(a1))


s1=zctemp(startedge,1);
s2=zctemp(stopedge,1);

%長さが4の倍数になるよう、s2側を少し広げる
s2=s2+4-mod(s2-s1+1,4);% 8->12 9->12 10->12 11->12
% s2=s2+3-mod(s2-s1,4);なら8->8 9->12 10->12 11->12 にできるが、分かりにくいので回避
%zcに渡すデータの範囲は
Nzc=s2-s1+1;
hani1=s1:s2; %このs1は重要
hani2=((s1-Nzc/4):(s2+Nzc/4));

%s2を増やしているけど、大丈夫か確認
if s2 >= zctemp(stopedge+1,1)
%    fprintf('warning: s2 is larger than next edge zctemp(stopedge+1,1) \n')
end


%----------------------------------------------zerocross
amoto=[a1(:,1)];
fs=192000;
N=Nzc;
NW=1.5*Nzc;
hani=hani2;
%fprintf('N=%d \n',N)
w=[blackman_hor(N/4) ones(1,N) fliplr(blackman_hor(N/4))]';
aw=w.*amoto(hani,:);
a=aw(((N/4)+1):((N/4)+N),:); %フェードがかかってない部分
            
Nbai=64;
v=overs(aw.*w,Nbai); %フェードをつけてからオーバーサンプリング
v=v((N/4*Nbai+1):(N/4*Nbai+N*Nbai),:); %これが元のN個のデータのNbaiオーバーサンプリングということ
%この一つ目が、s1点の元データのはずだが。
% v(1) amoto(s1) a(1)は一致していなければいけない
if (v(1)-amoto(s1))^2+(a(1)-amoto(s1))^2+(v(1)-a(1))^2>1e-10
%    fprintf('warning v(1) is not equal to amoto(s1) \n');
end

fprintf('max(v)= %d min(v)=%d \n',max(v),min(v))
fid=fopen("vmax.txt",'a+');
fprintf(fid,'max(v)= %d min(v)=%d \n',max(v),min(v));
fclose(fid);

for Lv=1:1
%符号がかわるところの検出
Nv=size(v)*[1 0]';
hugou=sign(v(:,Lv).*[v(1,Lv);v(1:(Nv-1),Lv)]);%縦ベクトルを仮定
basyo=find(hugou==-1);clear hugou;
% basyo(n)-1とbasyo(n)の間で符号が変わる
kaisuu=size(basyo)*[1 0]';

%oversamplingで、ゼロクロス点が増えることがないかどうか？

%kaisuuは、登り下りあり edgeは登りだけで数えた
%普通これが一致するが、一致しないといけないのかがいまいち？
%if abs(kaisuu-(2*(stopedge-startedge)+1))>0.5
%    fprintf('warning: number of edges do not match \n')
%end


%ゼロクロス点を求める
for l1=1:kaisuu
    hidari=basyo(l1)-1;%整数
    migi=basyo(l1);    %整数
    zccross(l1,Lv)=-v(migi,Lv)/(v(migi,Lv)-v(hidari,Lv))+migi;
end %l1
% zccrossは、oversampling後のindex。時間でいえば1/64単位。2なら2点目
% 1なら1点目だけど、それはない

for l1=1:(kaisuu)
    hidari=basyo(l1)-1;%整数
    migi=basyo(l1);    %整数
    if v(migi)>v(hidari)
        crosspm(l1,Lv)=1;
    else
        crosspm(l1,Lv)=-1;
    end
end

N1=size(zccross)*[1 0]';
zc2=zccross(11:(N1-10),Lv); %範囲をせばめる 最初10点、最後10点を削除
NL=size(zc2)*[1 0]'; 
%左CHの等間隔点を作成
y=zc2;
clear B;%前に使用あり
A(1,1)=sum((1:NL).^2);A(1,2)=sum(1:NL);A(2,1)=sum(1:NL);A(2,2)=NL;
B(1,1)=sum(y.*(1:NL)');B(2,1)=sum(y);
keisuu2=(inv(A)*B);
for l=1:NL
    xx(l,Lv)=keisuu2(1)*l+keisuu2(2);
end
% figure;plot(zc2-xx(:,Lv))
% std((zc2-xx(:,Lv))/fs/Nbai);
jitterhozon(:,Lv)=-(zc2-xx(:,Lv))/fs/Nbai;
zchozon(:,Lv)=zc2;
end %for Nv
fzc=96000*64/keisuu2(1); %zerocrossからの周波数
zcf=jitterhozon;

%zchozonとzctempの比較
% zchozonを求めるfittingでは、最初と最後10回のゼロクロスを削除している。
nagasa=max(size(zchozon));
%そこに対応するzctempの範囲
%zctemphani=(startedge+5):(startedge+5+nagasa-1);のはずだったが、波の数に変えたので
zctemphani=(startedge+5):(startedge+5+floor(nagasa/2)-1+mod(nagasa,2));
%これでnagasaが奇数でも偶数でも、以下が一致する
%size(zctemphani)
%size(1:2:nagasa)
% zchozonの基準点は、最初と最後の10回を削除する前のindexなので
% zctemp(startedge+5)は、s1+(zchozon(1,1)-1)/Nbaiに一致する
zctemp(startedge+5);
s1+(zchozon(1,1)-1)/Nbai;
%この後、zchozonは2つおきにみていくと一致するはず
ittikakunin=zctemp(zctemphani)-(s1+(zchozon(1:2:nagasa,1))/Nbai);
%figure;plot(ittikakunin)
if max(abs(ittikakunin))>2
%    fprintf('warning: zctemp and zchozon do not match \n')
end
%fprintf('number of zc = %d, first zc ch(moto) = %d, first zc ch(64bai) = %d \n',nagasa,zctemp(startedge+5),s1+(zchozon(1,1)-1)/Nbai)

%figure;plot(zchozon(:,2),jitterhozon(:,1))

%ヒルベルト変換　% 1-10なら、1, 2345, 6, 789(10)
%awをヒルベルト変換
N=max(size(aw));
a2=fft(aw);a2((N/2+2):N)=-a2((N/2+2):N);a3=imag(ifft(a2));
angle1=angle(aw(:,1)+i*a3(:,1));
angle2=unwrap(angle1);


%傾きの求めかた 横軸X 縦軸Yとする ax+bのフィッテングでa,bを求めるには、
%　A =[ sum(X.^2)  sum(X);  A[a; b]=[sum(X.*Y); sum(Y)]
%      sum(X)     N    ]
Y=angle2((Nzc/4+1):(Nzc/4+Nzc));
X=(1:max(size(Y)))';
N2=size(X)*[1 0]';
A=[sum(X.^2) sum(X);sum(X) N2];
keisuu=inv(A)*[sum(X.*Y);sum(Y)];
Y2=X.*keisuu(1)+keisuu(2);
%Yはアングル　Yが1増えるのに、1/keisuu(1)だけ要する。周期は2*pi/keisuu(1)なので、keusuu(1)が角振動数相当
% keisuu(1)*192000/(2*pi) =      1.200000000000810e+04
% このようにkeisuu(1)*192000が角振動数
omega0h=keisuu(1)*192000;
omega0h/(2*pi);
fh=omega0h/(2*pi);
fprintf('fc obtained by Hirbert transform = %d \n',fh)

%位相の初期値は
phi0h=keisuu(1)+keisuu(2);

%
jitter_hirbert=(Y-Y2)/(2*pi*12000);
