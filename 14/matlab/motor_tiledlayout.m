% モーターの回転の速さと電流を、tiledlayout で上下に並べる（説明用の例。R2019b 以降）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
% モーターの計算（9本目と同じ）
Vs = 10; R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;
f = @(t, x) [(Vs - R*x(1) - K*x(2))/L; ...
             (K*x(1) - b*x(2))/J];
[t, X] = ode45(f, [0 3], [0; 0]);
% t は時刻 [s]、X の1列目は電流 [A]、2列目は回転の速さ [rad/s]
% 上下に並べる
figure
tiledlayout(2, 1)         % 並べ方を決める（縦2・横1）
nexttile                  % 次の場所に進む
plot(t, X(:, 2))
ylabel('回転の速さ [rad/s]')
nexttile
plot(t, X(:, 1))
xlabel('時間 [s]')
ylabel('電流 [A]')
fontsize(gcf, 14, 'points')   % R2022a 以降
