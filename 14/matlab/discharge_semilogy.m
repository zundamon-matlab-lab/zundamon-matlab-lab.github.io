% コンデンサーの放電の電圧を、ふつうの軸と対数の軸で描く（説明用に式で作ったデータ）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
tD = 0:0.25:3;            % 時刻 [s]（モーターの t と混ざらない名前）
v = 10*exp(-2*tD);        % 電圧 [V]
% ふつうの軸
figure
plot(tD, v, 'o-')
xlabel('時間 [s]')
ylabel('電圧 [V]')
% 縦の軸だけ対数の目盛り
figure
semilogy(tD, v, 'o-')
xlabel('時間 [s]')
ylabel('電圧 [V]')
