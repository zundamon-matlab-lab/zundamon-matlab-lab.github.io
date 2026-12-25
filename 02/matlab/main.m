%% 測った数を貼り付けて、集計とグラフをまとめて作る（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」
%
%   1. 貼り付けた文字を数に直す（全角の数字・欠け・見出しがあっても読む）
%   2. 個数・平均・標準偏差・最大最小を表にして、図といっしょに残す
%   3. 行列の掛け算を、手で計算する式で確かめる
%   4. グラフの刻みを、どこまで細かくすればよいかを数で決める
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の数で使うときは、下の pasted を書きかえる。
%         表計算ソフトでコピーした直後なら pasted = clipboard("paste"); でもよい。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
% 測った数（説明用の例）。全角の「５０．１」と、測りそこねた「-」を、わざと入れてある
pasted = [
    "電圧 [V], 電流 [mA]"
    "5.01, 50.2"
    "4.99, 49.8"
    "5.02, 50.3"
    "5.00, ５０．１"
    "4.98, 49.7"
    "5.01, 50.1"
    "5.03, -"
    "5.00, 50.0"
    "4.99, 49.9"
    "5.01, 50.2"];
A = [1 2; 3 4];                         % 掛け算を確かめる行列（動画と同じ）
B = [5 6; 7 8];
steps        = [0.5 0.1 0.01];          % くらべる刻み [rad]（0.1 と 0.5 は動画で使った数）
targetError  = 0.002;                   % グラフのずれを、これより小さくしたい
resultFolder = "results";               % 結果を入れるフォルダー

%% 1. 貼り付けた文字を数に直す
D = parsePasted(pasted);
fprintf("%d 行 %d 列の数を読みました。\n", size(D.X))
if ~isempty(D.skipped)
    disp(D.skipped)                     % 数にできなかった文字があれば見せる
end

%% 2. 集計とグラフ
S = quickLook(D.X, D.names, D.units);
disp(S)
figLook = plotQuickLook(D.X, S);

%% 3. 行列の掛け算を、式で確かめる
C = A * B;
for row = 1:size(C, 1)
    for column = 1:size(C, 2)
        fprintf("C(%d,%d)：%s\n", row, column, explainProduct(A, B, row, column))
    end
end
fprintf("同じ場所どうしの掛け算 A.*B は\n")
disp(A .* B)

%% 4. サインとコサインのグラフと、刻みの細かさ
E = stepError(@sin, [0 2*pi], steps);
disp(E)
good = E.step(find(E.maxError < targetError, 1));   % 刻みは大きい順に並べてある
if isempty(good)
    warning("main:noGoodStep", "どの刻みも、ずれが %g より大きいです。steps に細かい刻みを足してください。", targetError)
    good = min(steps);
end
fprintf("ずれを %g より小さくするには、刻み %g で足ります。\n", targetError, good)

figWave = figure(Units="centimeters", Position=[2 2 14 8], Color="w");
x = 0:good:2*pi;
plot(x, sin(x), "-", LineWidth=1.5)
hold on
plot(x, cos(x), "--", LineWidth=1.5)
x = 0:max(steps):2*pi;
plot(x, sin(x), ".-", Color=[0.5 0.5 0.5], MarkerSize=10)
hold off
title("サインとコサイン", FontWeight="normal")
legend("sin（刻み " + good + "）", "cos（刻み " + good + "）", "sin（刻み " + max(steps) + "）", ...
    Location="southoutside", Orientation="horizontal", Box="off")
xlabel("x [rad]")
ylabel("値")
xlim([0 2*pi])
grid on

%% 残す
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
writetable(S, fullfile(resultFolder, "summary.csv"), Encoding="UTF-8")
writetable(E, fullfile(resultFolder, "step_error.csv"))
exportgraphics(figLook, fullfile(resultFolder, "quicklook.pdf"), ContentType="vector")
exportgraphics(figLook, fullfile(resultFolder, "quicklook.png"), Resolution=300)
exportgraphics(figWave, fullfile(resultFolder, "sine_cosine.pdf"), ContentType="vector")
exportgraphics(figWave, fullfile(resultFolder, "sine_cosine.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", resultFolder)
