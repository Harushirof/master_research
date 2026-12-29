function [s1 s2]=edgecount2(a1,startedge,stopedge,fc)

%1200秒測定して、300秒目から100秒使うイメージ
Ntrain=max(size(a1));

%50秒のうち、最初と最後の5秒はゼロ
%40秒間fc Hzで波があるので、波の数はfc*40=480000

% ゼロでなく、+ε、－εの高さで波を検出する　
% そうすると、上り、下がり、下がり、上り、の順で検出される
% 同じ点で２つ検出もあり

%NWAVES=12000*40;
NWAVES=fc*40;

thres_p=0.6;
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
            fprintf('warning abs(l-edgep-sample_per_syuuki)>5\n')
        end
        end
%同時にm_incとp_incを通過 flag_nami_in状態
    if p_inc&&m_inc&&flag_nami_in
        tempsum=tempsum+1;
        zctemp(tempsum)=edgep;
%24kHz改変
        sample_per_syuuki=192000/fc;
        if abs(l-edgep-sample_per_syuuki)>5
            fprintf('warning abs(l-edgep-sample_per_syuuki)>5\n')
        end
        flag_nami_in=true;
        edgep=l;
    end
    %隣り合う波の位置（thres_pのincrimentで判定）が大きすぎる
    if (tempsum>=2)&&(zctemp(tempsum)-zctemp(tempsum-1)>18)&&(flag_warning1~=tempsum)
          fprintf('warning:(zctemp(tempsum)-zctemp(tempsum-1)>18)\n zctemp(tempsum)=%d zctemp(tempsum-1)=%d tempsum=%d\n',zctemp(tempsum),zctemp(tempsum-1),tempsum);
        flag_warning1=tempsum;
    end %if
end %while

if tempsum>NWAVES
	fprintf('warning: tempsum>NWAVES \n');
    fprintf('number of waves = %d \n',NWAVES);
    fprintf('tempsum = %d \n',tempsum);
    for l=(NWAVES+1):tempsum
%        fprintf('warning: tempsum>NWAVES  tempsum=%d, zctemp(tempsum)=%d\n',l,zctemp(l,1))
    end
end

if abs(tempsum -NWAVES)>5
	fprintf('warning: number of waves does not match.  \n');
    fprintf('number of waves = %d \n',NWAVES);
    fprintf('tempsum = %d \n',tempsum);
    fprintf('first 5 points\n');
    for l=1:5
         fprintf('zctemp(%d)=%d\n',l,zctemp(l,1))
    end
    fprintf('last 5 points\n');
    for l=(tempsum-4):tempsum
      fprintf('zctemp(%d)=%d\n',l,zctemp(l,1))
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
    fprintf('warning: s2 is larger than next edge zctemp(stopedge+1,1) \n')
end

