% 3回ずつ測った回転の速さを、誤差棒で描いて保存する（説明用の例）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
V = (2:2:10)';                 % 電圧 [V]
W = [9.2 10.9 10.1; 18.7 21.4 20.0; 28.6 31.8 29.9;
     38.2 42.1 40.3; 47.9 52.6 50.1];   % [rad/s]
% 平均と標準偏差（行ごと）
m = mean(W, 2);
s = std(W, 0, 2);
% 誤差棒で描く
figure
errorbar(V, m, s, 'o', 'LineWidth', 1.5)
xlabel('電圧 [V]')
ylabel('回転の速さ [rad/s]')
fontsize(gcf, 14, 'points')   % R2022a 以降
% 保存する
exportgraphics(gcf, 'fig1.png', 'Resolution', 300)
