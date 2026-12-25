%% 自分の道具箱（関数の集まり）を作って使う見本（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 20本目「関数ファイルを作る」
%
% +labtools フォルダーが道具箱。中の関数は、labtools.spread(x) のように呼ぶ。
% 名前の前に labtools. が付くので、MATLAB の関数やほかの人の関数と名前がぶつからない。
%   1. 3 つの試料の平均・標準誤差・信頼区間を 1 つの表にする
%   2. 2 つの試料の平均の差と、その信頼区間を出す
%   3. 新しい関数とテストのひな型を作る
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ（+labtools の中には入らない）。
%         別のプログラムからも使うときは、+labtools の「1 つ上のフォルダー」を検索パスに入れる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
names = ["A" "B" "C"];                  % 試料の名前（値は動画と同じ）
data  = {[10.2 9.8 10.5], ...
         [12.1 12.6 11.9 12.4], ...
         [11.0 11.3 10.8 11.1 11.2]};
confidence   = 0.95;                    % 信頼区間（0.95 なら 95%）
pair         = ["C" "B"];               % 差をくらべる 2 つ（2 つ目 − 1 つ目）
newName      = "peakToPeak";            % ひな型を作る関数の名前
resultFolder = "results";               % 結果を入れるフォルダー

%% 0. 道具箱の一覧と、1 つの関数の使い方を見る
help labtools
help labtools.spread

%% 1. 3 つの試料をまとめて計算する
T = labtools.summarize(data, names, Confidence=confidence);
disp(T)
[~, s2] = labtools.spread(data{2});     % 動画と同じように、2 番目の出力だけも受け取れる
fprintf("%s の標準偏差だけを受け取ると %.4f\n", names(2), s2)

%% 2. 2 つの試料の平均の差
R = labtools.compare(data{names == pair(1)}, data{names == pair(2)}, Confidence=confidence);
fprintf("%s − %s の平均の差：%.2f（%g%% 信頼区間 %.2f〜%.2f）\n", ...
    pair(2), pair(1), R.difference, 100*confidence, R.low, R.high)
if R.includesZero
    disp("区間に 0 が入っています。このデータだけでは、差があるとは言い切れません。")
else
    disp("区間に 0 が入っていません。")
end

%% 3. 新しい関数のひな型を作る
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
if isfile(fullfile(resultFolder, newName + ".m"))
    fprintf("%s.m はもうあるので、作りません。\n", newName)
else
    files = labtools.newFunction(newName, resultFolder);
    fprintf("ひな型を作りました：%s\n", join(files, "、"))
end

%% 表と図を残す
writetable(T, fullfile(resultFolder, "summary.csv"), Encoding="UTF-8")
fig = figure(Units="centimeters", Position=[2 2 11 8], Color="w");
hold on
for k = 1:numel(data)
    plot(k + 0.12*linspace(-1, 1, numel(data{k})), data{k}, "o", Color=[0.55 0.55 0.55])
end
errorbar(1:height(T), T.mean, T.mean - T.low, T.high - T.mean, "s", ...
    Color=[0 0.45 0.74], MarkerFaceColor=[0 0.45 0.74], LineWidth=1.5, CapSize=12)
hold off
xlim([0.5 height(T)+0.5])
xticks(1:height(T))
xticklabels(T.name)
xlabel("試料")
ylabel("測った値")
title("灰色：1 回ごとの値、青：平均と " + 100*confidence + "% 信頼区間", FontWeight="normal")
grid on
box on
exportgraphics(fig, fullfile(resultFolder, "summary.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(resultFolder, "summary.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", resultFolder)
