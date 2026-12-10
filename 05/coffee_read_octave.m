% coffee_read.m と同じ計算を、GNU Octave で試す形（説明用の例）
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」
% Octave には readtable がないので、csvread で数の行列として読む。
% 「1, 0」は 1行目の見出しを飛ばす指定（行と列は 0 から数える）。列は名前ではなく番号で取り出す。
D = csvread('coffee.csv', 1, 0);
t = D(:,1);                  % 時間の列（T.time のかわり）
temp = D(:,2);               % 温度の列（T.temp のかわり）
temp(1)                      % → 90
temp(end)                    % → 36
sum(temp)                    % → 396
numel(temp)                  % → 7
mean(temp)                   % → 56.571（表示の桁数は MATLAB と違う）
max(temp)                    % → 90
min(temp)                    % → 36
diff(temp)                   % → -17 -12 -10 -6 -5 -4
plot(t, temp, '-o')
xlabel('time [min]')         % 日本語が描かれないことがあるので英字にした
ylabel('temperature [C]')
grid on
