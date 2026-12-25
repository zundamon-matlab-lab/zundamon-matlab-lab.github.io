%% 実験の記録帳を作り、確かめて、表とファイルに直す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 16本目「構造体とセル配列」
%
%   1. 試料の名前・温度・測った値・日付・メモを、構造体の配列（記録帳）にためる
%   2. 足りない項目・打ちまちがい・同じ名前を、まとめて見つける
%   3. 条件に合う記録だけを取り出す
%   4. 1 行が 1 試料の表と、1 行が 1 回の測定の表に直す
%   5. MAT・JSON・CSV に保存し、読み直して元と同じになるかを確かめる
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の実験で使うときは、「1. 記録帳を作る」の makeRecord の行を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
hotFrom      = 30;                      % この温度 [℃] 以上の記録を取り出す
fileTypes    = [".mat" ".json" ".csv"]; % 保存する形式
resultFolder = "results";               % 結果を入れるフォルダー

%% 1. 記録帳を作る（A と B は動画と同じ。C は 1 回しか測れなかった例）
s = makeRecord("A", 25, [10.2 9.8 10.5], Date="2026-11-18");
s(end+1) = makeRecord("B", 40, [12.1 12.6 11.9 12.4], Date="2026-11-18");
s(end+1) = makeRecord("C", 60, 13.7, Date="2026-11-20", Note="途中で試料が割れたので、1回だけ");
fprintf("%d 件の記録があります。\n", numel(s))

%% 2. 確かめる
problems = checkRecords(s);
if isempty(problems)
    disp("記録帳に問題はありません。")
else
    disp(problems)
end
% わざと 2 か所まちがえた記録帳で、見つかるかを見る
draft = s;
draft(2).tmp = 40;                      % temp と書くつもりだった
draft(3).name = "A";                    % 1 件目と同じ名前
disp("まちがいを入れた記録帳：")
disp(checkRecords(draft))

%% 3. 条件で取り出す
hot = s([s.temp] >= hotFrom);           % 温度を並べて比べ、合う記録だけを残す
fprintf("%g ℃以上：%s\n", hotFrom, join([hot.name], "・"))

%% 4. 表に直す
[summary, long] = recordsToTable(s);
disp(summary)
fprintf("1 回ずつの表は %d 行です。\n", height(long))

%% 5. 保存して、読み直す
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
for type = fileTypes
    file = fullfile(resultFolder, "records" + type);
    saveRecords(file, s)
    same = isequal(loadRecords(file), s);
    answer = ["違う" "同じ"];
    fprintf("%s：読み直すと、元と%s\n", file, answer(same + 1))
end
writetable(summary, fullfile(resultFolder, "summary.csv"), Encoding="UTF-8")

%% 図：記録帳から、そのまま描く
fig = figure(Units="centimeters", Position=[2 2 12 8], Color="w");
hold on
for k = 1:numel(s)
    plot(repmat(s(k).temp, size(s(k).data)), s(k).data, "o", Color=[0.5 0.5 0.5])
end
errorbar(summary.temp, summary.mean, summary.std, "s", Color=[0 0.45 0.74], ...
    LineWidth=1.5, MarkerFaceColor="w", CapSize=10)
text(summary.temp + 1.5, summary.mean, summary.name)
hold off
xlabel("温度 [℃]")
ylabel("測った値")
title("灰色：1 回ごとの値、四角：平均 ± 標準偏差", FontWeight="normal")
xlim([min(summary.temp)-5 max(summary.temp)+5])
grid on
box on
exportgraphics(fig, fullfile(resultFolder, "records.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(resultFolder, "records.png"), Resolution=300)
fprintf("表と図も %s に保存しました。\n", resultFolder)
