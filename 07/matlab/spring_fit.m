% ばねの長さに近似直線を引く（説明用の例）
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」
% データを読み込む
T = readtable('spring.csv');
x = T.weight;
y = T.len;
% 何次の式で近似するか
n = 1;
% 係数と合い具合を求める
[p, S] = polyfit(x, y, n)
S.rsquared
% 点と、近似の線を描く
xx = 0:0.1:300;
yy = polyval(p, xx);
plot(x, y, 'o')
hold on
plot(xx, yy)
hold off
xlabel('おもりの重さ [g]')
ylabel('ばねの長さ [cm]')
legend('測定', '近似の線')
