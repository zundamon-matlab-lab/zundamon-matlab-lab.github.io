% ノイズのある位置を微分する（説明用の例。ノイズは乱数なので、図は毎回少し変わる）
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」
tn = 0:0.01:2;                              % 時刻 [s]（0.01 秒ごと）
xn = 0.5*tn.^2 + 0.002*randn(size(tn));     % 位置 [m]（2 mm くらいのノイズを足した）
vRaw = gradient(xn, tn);                    % そのまま微分
vSmooth = gradient(movmean(xn, 11), tn);    % 11 点の移動平均でならしてから微分
figure
plot(tn, vRaw, tn, vSmooth)
xlabel('時間 [s]')
ylabel('速度 [m/s]')
legend('なめらかにする前', 'なめらかにした後', 'Location', 'northwest')
