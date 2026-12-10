% ふたなし・ふたありの2本の線を重ねて描き、画像に保存する（説明用の例）
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」
% データを読み込む
T = readtable('coffee2.csv');
% 2本の線を重ねて描く
plot(T.time, T.open, '-o', 'LineWidth', 2)
hold on
plot(T.time, T.lid, '-^', 'LineWidth', 2)
hold off
% 見た目を整える
legend('ふたなし', 'ふたあり')
xlim([0 30])
ylim([30 100])
xlabel('時間 [分]')
ylabel('温度 [℃]')
title('コーヒーの冷め方')
grid on
% 画像に保存する
exportgraphics(gcf, 'coffee.png')
