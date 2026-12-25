% 信号を移動平均（movmean）でなめらかにして、元の信号と重ねて描く（説明用の例）
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」
% 信号を用意する（説明用の例）
Fs = 1000;      % サンプリング周波数 [Hz]
N = 1000;       % 点の数
t = (0:N-1)/Fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*50*t);
% 窓の幅（点の数）
k = 20;
% 移動平均でなめらかにする
y = movmean(x, k);
% 元の信号と重ねて描く
figure
plot(t, x)
hold on
plot(t, y, 'LineWidth', 2)
hold off
xlabel('時間 [s]')
legend('元の信号', '移動平均')
