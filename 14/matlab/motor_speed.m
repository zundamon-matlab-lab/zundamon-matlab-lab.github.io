% モーターの回転の速さのグラフに、軸の名前と単位を付け、字を大きくする（説明用の例）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
% モーターの計算（9本目と同じ）
Vs = 10; R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;
f = @(t, x) [(Vs - R*x(1) - K*x(2))/L; ...
             (K*x(1) - b*x(2))/J];
[t, X] = ode45(f, [0 3], [0; 0]);
% t は時刻 [s]、X の1列目は電流 [A]、2列目は回転の速さ [rad/s]
figure
plot(t, X(:, 2), 'LineWidth', 1.5)
xlabel('時間 [s]')
ylabel('回転の速さ [rad/s]')
fontsize(gcf, 14, 'points')   % R2022a 以降（古い MATLAB では set(gca, 'FontSize', 14)）
