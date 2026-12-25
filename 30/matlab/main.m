%% 条件ごとに、平均・ばらつき・95 % 信頼区間をまとめて、表と図にする（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」
%
% 動画の unique と accumarray でしたことを、条件の列がいくつあっても使える形にしたもの。
%   1. 条件の組み合わせごとに、回数・欠けの数・平均・標準偏差・標準誤差・信頼区間を出す
%   2. 1 回も測っていない組み合わせを見つける（表に出ないので、気づきにくい）
%   3. 平均の棒と誤差棒に、1 回ずつの測定の点を重ねて描く
%   4. 表と図を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（説明用の例：温度 3 通り × 試料 2 通りで、センサーの電圧をくり返し測った）
cfg.file       = "experiment.csv";            % 1 回の測定が 1 行の CSV
cfg.groups     = ["temperature" "sample"];    % 条件の列（1 つでも 3 つ以上でもよい）
cfg.value      = "voltage";                   % 測った値の列
cfg.confidence = 0.95;                        % 信頼区間の信頼係数
cfg.errorBar   = "ci";                        % 誤差棒："ci"（信頼区間）・"sd"（標準偏差）・"se"（標準誤差）
cfg.xLabel     = "温度 [℃]";
cfg.yLabel     = "電圧 [V]";
cfg.resultFolder = "results";

%% 読む
T = readtable(cfg.file, TextType="string");
fprintf("%s：%d 回の測定を読みました。\n", cfg.file, height(T))

%% 条件ごとにまとめる
S = summarizeByGroup(T, cfg.groups, cfg.value, Confidence=cfg.confidence);
disp(S)
few = S.n < 3;
if any(few)
    fprintf("使えた回数が 2 回以下の組み合わせが %d 個あります。ばらつきの見積もりは、あてになりません。\n", nnz(few))
end

%% 測っていない組み合わせ
M = missingCombinations(T, cfg.groups);
if isempty(M)
    disp("条件の組み合わせは、全部そろっています。")
else
    fprintf("1 回も測っていない組み合わせが %d 個あります。\n", height(M))
    disp(M)
end

%% 図と表を残す
fig = plotGroups(T, S, cfg.groups, cfg.value, ErrorBar=cfg.errorBar, XLabel=cfg.xLabel, YLabel=cfg.yLabel);
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
exportgraphics(fig, fullfile(cfg.resultFolder, "groups.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "groups.png"), Resolution=300)
writetable(S, fullfile(cfg.resultFolder, "summary.csv"), Encoding="UTF-8")
if ~isempty(M)
    writetable(M, fullfile(cfg.resultFolder, "not_measured.csv"), Encoding="UTF-8")
end
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
