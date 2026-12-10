% 今と過去の点だけで平均する filter と、movmean を比べる（説明用の例）
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」
Fs = 1000;
N = 1000;
t = (0:N-1)/Fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*50*t);
% 今の点と、その前の19点の平均（最初の19点は、測り始める前を 0 として計算する）
b = ones(1, 20)/20;
y2 = filter(b, 1, x);
figure
plot(t, x, t, movmean(x, 20), t, y2)
legend('元の信号', '移動平均', 'filter')
