%% 測定データの欠けを調べ、短い欠けだけを埋めて、埋めた印を残す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」
%
% 欠けを埋めた値は「測った値」ではなく「見積もった値」なので、次の順に進める。
%   1. 欠損コード（-999 など）を NaN にし、行そのものがない時刻も NaN の行として入れる
%   2. どこが、何点、何分間欠けているかを表にする
%   3. 測れている所をわざと隠して埋めてみて、埋めた値がどれくらいずれるかを確かめる
%   4. ずれが許せる長さの欠けだけを埋め、長い欠けは NaN のまま残す
%   5. 埋めた行に印を付けて保存する（あとで取り除ける）
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（説明用の例：1 分おきに 3 時間測った室温）
cfg.file        = "room.csv";
cfg.timeColumn  = "time";               % 時間の列 [分]
cfg.valueColumn = "temp";               % 値の列 [℃]
cfg.missingCode = -999;                 % 測れなかったときに入る数（測定器の説明書で確かめる）
cfg.interval    = 1;                    % 測る間隔 [分]
cfg.method      = "linear";             % 埋め方："linear"・"pchip"・"previous"
cfg.tolerance   = 0.25;                 % 埋めた値のずれは、ここまで許す [℃]（95 % の点で）
cfg.testLengths = [1 2 3 4 6 8 12];     % わざと隠してみる点の数
cfg.resultFolder = "results";

%% 1. 読んで、欠けを NaN にそろえる
T = readtable(cfg.file, VariableNamingRule="preserve");
raw = standardizeMissing(double(T.(cfg.valueColumn)), cfg.missingCode);
[t, x, nInserted] = insertMissingRows(T.(cfg.timeColumn), raw, cfg.interval);
fprintf("%d 行を読みました。行がなかった %d 点を NaN として入れました。\n", height(T), nInserted)

%% 2. 欠けの表
G = gapReport(t, x);
fprintf("%d 点のうち %d 点が欠けています（%d か所）。\n", numel(x), nnz(isnan(x)), height(G))
disp(G)

%% 3. わざと隠して、埋め方ごとのずれを調べる
C = compareFillMethods(t, x, cfg.testLengths, ["linear" "pchip" "previous"]);
disp(unstack(C(:, ["nHidden" "method" "error95"]), "error95", "method"))
mine = C(C.method == cfg.method, :);
passed = cumprod(mine.error95 <= cfg.tolerance) == 1;    % 短い方から続けて合格した所まで
if any(passed)
    maxGap = max(mine.gap(passed));
else
    maxGap = 0;
end
fprintf("%s で、95 %% の点のずれが %g ℃ 以下なのは、間が %g 分までの欠けです。\n", ...
    cfg.method, cfg.tolerance, maxGap)

%% 4. 短い欠けだけを埋める
[y, filled] = fillShortGaps(t, x, maxGap, Method=cfg.method);
fprintf("%d 点を埋め、%d 点は NaN のまま残しました。\n", nnz(filled), nnz(isnan(y)))
fprintf("平均：欠けを飛ばして %.3f ℃、短い欠けを埋めたあと %.3f ℃\n", ...
    mean(x, "omitnan"), mean(y, "omitnan"))

%% 5. 図と、印つきのデータを残す
fig = plotGaps(t, x, y, filled, C, cfg.tolerance);
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
exportgraphics(fig, fullfile(cfg.resultFolder, "gaps.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "gaps.png"), Resolution=300)
writetable(G, fullfile(cfg.resultFolder, "gap_report.csv"))
writetable(table(t, x, y, filled, VariableNames=["time" "measured" "used" "filled"]), ...
    fullfile(cfg.resultFolder, "filled.csv"))
fprintf("図と表を %s に保存しました。filled が 1 の行は、測った値ではなく見積もった値です。\n", cfg.resultFolder)
