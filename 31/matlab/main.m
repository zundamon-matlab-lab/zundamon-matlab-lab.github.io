%% ファイル名から条件の表を作り、条件つきで全部のデータを読む（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」
%
% 名前の付け方を、下の cfg.template に 1 か所だけ書く。{ } の中が取り出したい条件の名前。
%   1. フォルダーの全部のファイル名を決まりとくらべ、条件（数・文字）の表にする
%      マイナスや小数（-10.5）も読む。合わない名前は、どこが合わないかを表に残す
%   2. 同じ条件のファイルが重なっていないかを調べる（40C と 040C も同じ条件とみなす）
%   3. 条件の順（文字の順ではなく、数の順）に並べて、全部のデータを 1 つの表に読む
%   4. 条件ごとの平均・図・表を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.folder    = "data";                                       % CSV を入れたフォルダー
cfg.template  = "{material}_{temperature}C_run{run}";         % 名前の付け方（拡張子は書かない）
cfg.numeric   = ["temperature" "run"];                        % 数として読む条件
cfg.sortBy    = ["temperature" "run"];                        % この順に並べる
cfg.xName     = "temperature";                                % 図の横軸にする条件
cfg.value     = "voltage_V";                                  % CSV の中の、平均を出す列
cfg.xLabel    = "温度 [℃]";
cfg.yLabel    = "電圧の平均 [V]";
cfg.resultFolder = "results";

%% 1. 名前を表にする
files = dir(fullfile(cfg.folder, "*.csv"));
if isempty(files)
    error("main:noFiles", "%s に CSV が見つかりません。現在のフォルダーを確かめてください。", cfg.folder)
end
P = parseFileNames(string({files.name}), cfg.template, Numeric=cfg.numeric);
good = P(P.ok, :);
fprintf("%d 個のうち、%d 個の名前を読めました。\n", height(P), height(good))
if any(~P.ok)
    disp("決まりに合わなかったファイル（このあとの計算には入れません）：")
    disp(P(~P.ok, ["file" "reason"]))
end

%% 2. 同じ条件の重なり
fields = setdiff(string(P.Properties.VariableNames), ["file" "ok" "reason"], "stable");
[~, first] = unique(good(:, fields));       % 同じ条件のうち、1 つ目の行の番号
again = setdiff((1:height(good))', first);
if ~isempty(again)
    warning("main:sameCondition", "同じ条件のファイルがあります。先に見つかった方だけを使い、次は外しました：%s", ...
        join(good.file(again), "、"))
    good(again, :) = [];
end

%% 3. 条件の順に並べて、全部読む
good = sortrows(good, cfg.sortBy);
L = readAllFiles(cfg.folder, good, fields);
fprintf("%d 個のファイルから、全部で %d 行を読みました。\n", height(good), height(L))

%% 4. ファイルごとの平均
[k, R] = findgroups(L(:, ["file" fields]));
R.nPoints = accumarray(k, 1);
R.average = accumarray(k, L.(cfg.value), [], @mean);
R.sd      = accumarray(k, L.(cfg.value), [], @std);
R = sortrows(R, cfg.sortBy);
disp(R)

fig = figure(Units="centimeters", Position=[2 2 14 9], Color="w");
ax = axes(fig);
plot(ax, R.(cfg.xName), R.average, "o", MarkerSize=8, LineWidth=1.2)
xlabel(ax, cfg.xLabel)
ylabel(ax, cfg.yLabel)
title(ax, "丸 1 つが 1 ファイルの平均", FontWeight="normal")
grid(ax, "on")
margin = 0.05*(max(R.(cfg.xName)) - min(R.(cfg.xName)));
xlim(ax, [min(R.(cfg.xName)) - margin, max(R.(cfg.xName)) + margin])

%% 結果を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(P, fullfile(cfg.resultFolder, "file_list.csv"), Encoding="UTF-8")
writetable(L, fullfile(cfg.resultFolder, "all_data.csv"), Encoding="UTF-8")
writetable(R, fullfile(cfg.resultFolder, "summary.csv"), Encoding="UTF-8")
exportgraphics(fig, fullfile(cfg.resultFolder, "summary.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "summary.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
