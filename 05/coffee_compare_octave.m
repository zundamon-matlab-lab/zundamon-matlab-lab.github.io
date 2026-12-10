% coffee_compare.m と同じグラフを、GNU Octave で描いて保存する形（説明用の例）
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」
% Octave には readtable と exportgraphics がないので、csvread で読み、saveas で保存する。
D = csvread('coffee2.csv', 1, 0);
t = D(:,1);
nolid = D(:,2);              % ふたなし（open の列）
lid = D(:,3);                % ふたあり（lid の列）
mean(nolid)
plot(t, nolid, '-o', 'LineWidth', 2)
hold on
plot(t, lid, '-^', 'LineWidth', 2)
hold off
legend('nolid', 'lid')       % 日本語が描かれないことがあるので英字にした
xlim([0 30])
ylim([30 100])
grid on
saveas(gcf, 'coffee.png')
