% この回のグラフを GNU Octave で描く（説明用の例）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
% Octave にない fontsize・tiledlayout・yyaxis・exportgraphics を、set・subplot・plotyy・print に置き換えた版
% モーターの計算（9本目と同じ）
Vs = 10; R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;
f = @(t, x) [(Vs - R*x(1) - K*x(2))/L; ...
             (K*x(1) - b*x(2))/J];
[t, X] = ode45(f, [0 3], [0; 0]);
% t は時刻 [s]、X の1列目は電流 [A]、2列目は回転の速さ [rad/s]

% 軸の名前と単位・字の大きさ（fontsize のかわりに、グラフを描いた直後に set）
figure
plot(t, X(:, 2), 'LineWidth', 1.5)
xlabel('時間 [s]')
ylabel('回転の速さ [rad/s]')
set(gca, 'FontSize', 14)

% 上下に並べる（tiledlayout のかわりに subplot）
figure
subplot(2, 1, 1)
plot(t, X(:, 2))
ylabel('回転の速さ [rad/s]')
set(gca, 'FontSize', 14)
subplot(2, 1, 2)
plot(t, X(:, 1))
xlabel('時間 [s]')
ylabel('電流 [A]')
set(gca, 'FontSize', 14)

% 誤差棒（3回ずつ測った例）と保存（exportgraphics のかわりに print）
V = (2:2:10)';
W = [9.2 10.9 10.1; 18.7 21.4 20.0; 28.6 31.8 29.9;
     38.2 42.1 40.3; 47.9 52.6 50.1];
m = mean(W, 2);
s = std(W, 0, 2);
figure
h = errorbar(V, m, s, 'o');       % Octave の errorbar は 'LineWidth' を一緒に渡せない
set(h, 'LineWidth', 1.5)
xlabel('電圧 [V]')
ylabel('回転の速さ [rad/s]')
set(gca, 'FontSize', 14)
print('-dpng', '-r300', 'fig1.png')
print('-dpdf', 'fig1.pdf')        % 余白が MATLAB と違うことがある

% 2つの縦軸（yyaxis のかわりに plotyy）
figure
[ax, hL, hR] = plotyy(t, X(:, 2), t, X(:, 1));
ylabel(ax(1), '回転の速さ [rad/s]')
ylabel(ax(2), '電流 [A]')
set(hR, 'LineStyle', '--')
xlabel('時間 [s]')
legend([hL, hR], '回転の速さ（左軸）', '電流（右軸）')
