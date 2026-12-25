%% 測定データの CSV を読み、表・図・整えた CSV にする（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」
%
% 動画の「読む → 計算する → 重ねて描く → 保存する」を、自分の測定データで使える形にしたもの。
%   1. 見出しの行を自動で探して読む（上にメモの行があってもよい。日本語の見出しでもよい）
%   2. 数にできない欄を NaN にして、列ごとの欠けの数を知らせる
%   3. 個数・平均・最小・最大・いちばん急に変わった所を、列ごとに表にする
%   4. 何本でも重ねた図（PDF と PNG）と、整えた CSV を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file    = "coffee_memo.csv";                          % 読む CSV
cfg.columns = ["時間 [分]" "ふたなし [℃]" "ふたあり [℃]"];  % 使う列の見出し。1つ目が横軸
cfg.names   = ["time" "open" "lid"];                      % 表の中で使う短い名前（半角の英字）
cfg.units   = ["min" "degC" "degC"];                      % 列の単位
cfg.labels  = ["ふたなし" "ふたあり"];                      % 凡例の名前（2つ目の列から）
cfg.xLabel  = "時間 [分]";
cfg.yLabel  = "温度 [℃]";
cfg.xLim    = [0 30];                                     % 軸の範囲。自動にするときは []
cfg.yLim    = [30 100];
cfg.resultFolder = "results";                             % 結果を入れるフォルダー

%% 読む
[D, info] = loadMeasurements(cfg.file, cfg.columns, Names=cfg.names, Units=cfg.units);
fprintf("%s：%d 行目を見出しとして、%d 行のデータを読みました（文字コード %s）。\n", ...
    cfg.file, info.headerLine, height(D), info.encoding)
for k = find(info.nMissing > 0)
    fprintf("  %s に、数でない欄が %d 個あります（NaN にしました）。\n", cfg.columns(k+1), info.nMissing(k))
end
disp(D)

%% 列ごとにまとめる
S = summarizeSeries(D);
disp(S)

%% 2つの列の差（2列以上あるとき。1つ目の列を基準にする）
if width(D) >= 3
    difference = D{:, 3:end} - D{:, 2};
    [biggest, at] = max(abs(difference), [], 1);
    for k = 1:numel(biggest)
        fprintf("%s と %s の差は、%g %s のとき最大で %g %s。\n", cfg.labels(k+1), cfg.labels(1), ...
            D{at(k), 1}, cfg.units(1), biggest(k), cfg.units(2))
    end
end

%% 図・表・整えたデータを残す
fig = plotSeries(D, Labels=cfg.labels, XLabel=cfg.xLabel, YLabel=cfg.yLabel, ...
    XLim=cfg.xLim, YLim=cfg.yLim);
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
exportgraphics(fig, fullfile(cfg.resultFolder, "series.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "series.png"), Resolution=300)
writetable(S, fullfile(cfg.resultFolder, "summary.csv"))
clean = D;
clean.Properties.VariableNames = cfg.names + "_" + cfg.units;    % 見出しに単位も残す
writetable(clean, fullfile(cfg.resultFolder, "clean.csv"))
fprintf("図・表・整えた CSV を %s に保存しました。\n", cfg.resultFolder)
