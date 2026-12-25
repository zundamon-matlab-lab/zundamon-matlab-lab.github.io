%% 測定値の合格・不合格を、理由つきでまとめて判定する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」
%
%   1. 測定の表と、項目ごとの下限・上限の表を読む
%   2. 全部の値を判定し、不合格の理由を文にする（for と if で 1 つずつ・まとめて、の 2 通り）
%   3. 項目ごと・試料ごとの合格率と、その 95% 信頼区間を出す
%   4. 点数を段階に分ける、値が落ち着いたら読むのをやめる、という条件分岐の例
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、data の 2 つの CSV と、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
measurementFile = fullfile("data", "measurements.csv");   % 1 行が 1 試料
limitFile       = fullfile("data", "limits.csv");         % 1 行が 1 項目（空の所は、上限・下限なし）
borders    = [60 80];                                     % 点数の境目（動画と同じ）
levelNames = ["不合格" "合格" "よくできました"];
scores     = [85 40 72];                                  % 動画の 3 人の点数
readings   = [21.0 23.1 24.2 24.7 24.9 25.0 25.0 24.9];   % くり返し読んだ温度 [℃]
settleRange = 0.2;                                        % この幅 [℃] に
settleCount = 3;                                          % 続けて 3 回入ったら、落ち着いたとみなす
resultFolder = "results";

%% 1. 読む
T = readtable(measurementFile, TextType="string", Encoding="UTF-8");
limits = readtable(limitFile, TextType="string", Encoding="UTF-8");
fprintf("%d 試料、%d 項目を読みました。\n", height(T), height(limits))
disp(limits)

%% 2. 判定する
J = judgeTable(T, limits);                                % まとめて比べる
sameAnswer = isequaln(J, judgeTable(T, limits, Method="loop"));   % for と if で 1 つずつ
if ~sameAnswer
    error("main:differentAnswer", "2 通りの書き方で、答えが違います。")
end
disp("合格でないもの：")
disp(J(J.code ~= "ok", ["sample" "item" "value" "code" "reason"]))

%% 3. 合格率
byItem   = summarizeJudge(J, "item");
bySample = summarizeJudge(J, "sample");
bySample.allPassed = bySample.passed == height(limits);   % 全部の項目を測って、全部合格
disp(byItem)
fprintf("全部の項目に合格した試料：%d／%d（%s）\n", nnz(bySample.allPassed), height(bySample), ...
    join(bySample.sample(bySample.allPassed), "・"))

%% 4. 条件分岐の例：段階に分ける・早く終わる
disp(table(scores.', gradeScore(scores, borders, levelNames).', VariableNames=["score" "grade"]))
[index, value] = findSettled(readings, settleRange, settleCount);
if isnan(index)
    disp("最後まで落ち着きませんでした。読む回数を増やしてください。")
else
    fprintf("%d 回目で落ち着きました（最後の %d 回の平均 %.2f ℃）。\n", index, settleCount, value)
end

%% 残す
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
writetable(J, fullfile(resultFolder, "judge.csv"), Encoding="UTF-8")
writetable(byItem, fullfile(resultFolder, "pass_rate_by_item.csv"), Encoding="UTF-8")
writetable(bySample, fullfile(resultFolder, "pass_rate_by_sample.csv"), Encoding="UTF-8")
fig = plotJudge(J, limits);
exportgraphics(fig, fullfile(resultFolder, "judge.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(resultFolder, "judge.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", resultFolder)
