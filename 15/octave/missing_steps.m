% 測れなかった所（NaN）を見つけ、取り除き、埋める（説明用の例）
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」
% GNU Octave では、先に pkg load statistics を実行する（rmmissing と fillmissing のため）
t = 0:10;                       % 時間 [分]
x = [20.1 20.5 NaN 21.4 21.8 NaN NaN 23.0 23.5 23.9 24.2];   % 温度 [℃]
figure
plot(t, x, 'o-')                % NaN の所は描かずに飛ばす
% NaN があると、平均も NaN
mean(x)
mean(x, 'omitnan')              % NaN を省いて平均
% NaN を見つける
bad = isnan(x)                  % NaN の場所に 1
sum(bad)                        % NaN の数
find(bad)                       % NaN の場所の番号
x == NaN                        % NaN は自分自身とも等しくならないので、全部 0
% NaN を取り除く（時刻も同じ印で）
ok = ~bad;
x2 = x(ok);
t2 = t(ok);
numel(x2)
figure
plot(t2, x2, 'o')               % 測れた点だけを、点で描く
rmmissing(x)                    % R2016b 以降
% NaN を埋める
xi = interp1(t2, x2, t)         % 直線で埋める（線形内挿）
fillmissing(x, 'linear')        % R2016b 以降
fillmissing(x, 'previous')      % 直前に測れた値で埋める
