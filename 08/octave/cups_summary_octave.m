% data フォルダーにある4つのカップの CSV を、まとめて読む：GNU Octave 用（説明用の例）
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」
% readtable・table・writetable・strings の代わりに、csvread とセル配列と fprintf を使う
folder = 'data';
files = dir(fullfile(folder, '*.csv'));
n = numel(files);
% 答えを入れる入れ物（名前はセル配列。{ } で取り出す）
names = cell(n, 1);
lastTemp = zeros(n, 1);
t60 = zeros(n, 1);
% グラフの準備
figure
hold on
% 1つずつ読んで、ためる（csvread の 1, 0：1行目の見出しを飛ばす）
for k = 1:n
    M = csvread(fullfile(folder, files(k).name), 1, 0);
    time = M(:, 1);
    temp = M(:, 2);
    names{k} = files(k).name;
    lastTemp(k) = temp(end);
    idx = find(temp <= 60, 1);
    if isempty(idx)
        t60(k) = NaN;
    else
        t60(k) = time(idx);
    end
    plot(time, temp, 'o-', 'LineWidth', 2)
end
% 仕上げ：凡例・軸の名前・保存（表のかわりに result.csv に書き出す）
hold off
legend(names)
xlabel('時間 [分]')
ylabel('温度 [℃]')
fid = fopen('result.csv', 'w');
fprintf(fid, 'names,lastTemp,t60\n');
for k = 1:n
    fprintf(fid, '%s,%g,%g\n', names{k}, lastTemp(k), t60(k));
end
fclose(fid);
lastTemp
t60
