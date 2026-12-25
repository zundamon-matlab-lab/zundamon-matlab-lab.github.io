%% 測定データに多項式を当てはめ、どこまで信じてよいかも出す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」
%
% ばねの長さ（spring.csv）とコーヒーの温度（coffee.csv）で、次のことをする。
%   1. 1 点ずつ外して確かめる方法で、何次の式がよいかを比べる
%   2. 選んだ次数で当てはめ、係数の 95% 信頼区間を求める
%   3. 測っていない所の値を、区間つきで見積もる（測った範囲の外は、次数で答えが変わる）
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg(1).file = "spring.csv";              % 読む CSV
cfg(1).x = "weight";                     % 横軸の列の名前
cfg(1).y = "len";                        % 縦軸の列の名前
cfg(1).xText = "おもりの重さ [g]";
cfg(1).yText = "ばねの長さ [cm]";
cfg(1).xNew = 120;                       % 見積もりたい所（測った範囲の中）
cfg(1).xFar = 1000;                      % 範囲の外の例（次数による違いを見るだけ）

cfg(2).file = "coffee.csv";
cfg(2).x = "time";
cfg(2).y = "temp";
cfg(2).xText = "時間 [分]";
cfg(2).yText = "温度 [℃]";
cfg(2).xNew = 12;
cfg(2).xFar = 60;

maxDegree    = 4;                        % 何次まで比べるか
confidence   = 0.95;                     % 区間の割合
resultFolder = "results";                % 結果を入れるフォルダー

%% データごとに計算する
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
for k = 1:numel(cfg)
    c = cfg(k);
    D = readtable(c.file);
    x = D.(c.x);
    y = D.(c.y);
    [~, name] = fileparts(c.file);
    fprintf("\n===== %s（%d 点）=====\n", c.file, numel(x))

    % 何次の式がよいか
    C = compareDegrees(x, y, maxDegree, At=c.xFar);
    [~, best] = min(C.looRmse);
    fprintf("1 点ずつ外したときのずれ looRmse がいちばん小さいのは %d 次（yAt は x = %g での値）\n", ...
        C.degree(best), c.xFar)
    disp(C)

    % 選んだ次数で当てはめる
    fit = fitPolynomial(x, y, C.degree(best), Confidence=confidence);
    fprintf("%d 次の式の係数と %g%% 信頼区間（残差の標準偏差 %.3g、決定係数 %.4f）\n", ...
        fit.degree, 100*confidence, fit.s, fit.r2)
    disp(fit.coefficients)

    % 測っていない所の見積もり
    P = predictPolynomial(fit, c.xNew);
    fprintf("%s = %g のとき：%.4g（式の範囲 %.4g〜%.4g、次の 1 回が入る範囲 %.4g〜%.4g）\n", ...
        c.x, P.x, P.y, P.lineLow, P.lineHigh, P.newLow, P.newHigh)

    % 表と図を残す
    writetable(C, fullfile(resultFolder, name + "_degrees.csv"))
    writetable(fit.coefficients, fullfile(resultFolder, name + "_coefficients.csv"), WriteRowNames=true)
    fig = plotPolynomial(fit, x, y, c.xText, c.yText);
    exportgraphics(fig, fullfile(resultFolder, name + "_fit.pdf"), ContentType="vector")
    exportgraphics(fig, fullfile(resultFolder, name + "_fit.png"), Resolution=300)
end
fprintf("\n表と図を %s に保存しました。\n", resultFolder)
