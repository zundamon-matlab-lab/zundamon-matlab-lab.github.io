% data フォルダーにある4つのカップの CSV を、まとめて読んで表にする（説明用の例）
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」
% data フォルダーの CSV を、まとめて処理する
folder = 'data';
files = dir(fullfile(folder, '*.csv'));
n = numel(files);
% 答えを入れる入れ物
names = strings(n, 1);
lastTemp = zeros(n, 1);
t60 = zeros(n, 1);
% グラフの準備
figure
hold on
% 1つずつ読んで、ためる
for k = 1:n
    T = readtable(fullfile(folder, files(k).name));
    names(k) = files(k).name;
    lastTemp(k) = T.temp(end);
    idx = find(T.temp <= 60, 1);
    if isempty(idx)
        t60(k) = NaN;
    else
        t60(k) = T.time(idx);
    end
    plot(T.time, T.temp, 'o-', 'LineWidth', 2)
end
% 仕上げ：凡例・軸の名前・表・保存
hold off
legend(names)
xlabel('時間 [分]')
ylabel('温度 [℃]')
R = table(names, lastTemp, t60)
writetable(R, 'result.csv')
