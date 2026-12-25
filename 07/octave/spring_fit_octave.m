% ばねの長さに近似直線を引く：GNU Octave・R2024a より前の MATLAB 用（説明用の例）
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」
% データを読み込む（1, 0：1行目の見出しを飛ばす。ここでは行と列を0から数える）
D = csvread('spring.csv', 1, 0);
x = D(:, 1);    % weight（おもりの重さ [g]）
y = D(:, 2);    % len（ばねの長さ [cm]）
% 何次の式で近似するか
n = 1;
% 係数と合い具合を求める（決定係数は式で計算する）
p = polyfit(x, y, n)
yfit = polyval(p, x);
R2 = 1 - sum((y - yfit).^2) / sum((y - mean(y)).^2)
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
