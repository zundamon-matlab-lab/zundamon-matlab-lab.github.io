%% くり返し測った値の平均・ばらつきと、その確からしさをまとめる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 17本目「測った値のばらつき」
%
% data/voltage.csv（5 V の電源を 20 回測った例）で、次のことをする。
%   1. 平均・標準偏差・標準誤差と、平均の 95% 信頼区間を求める
%   2. 飛び離れた値に印を付ける（消さない）
%   3. 目標の精度にするには、あと何回測ればよいかを見積もる
%   4. 「95% 信頼区間」が本当に 95% 当たるかを、乱数で確かめる
%   5. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file         = fullfile("data", "voltage.csv");
cfg.column       = "voltage";                % 測った値の列の名前
cfg.label        = "電圧 [V]";
cfg.unit         = "V";
cfg.step         = 0.01;                     % 測定器の読みの刻み（ヒストグラムの区間の幅）
cfg.confidence   = 0.95;                     % 信頼区間の割合
cfg.targets      = [0.01 0.005 0.002 0.001]; % 平均の区間を ± いくつにしたいか
cfg.resultFolder = "results";

%% 読む
D = readtable(cfg.file);
x = D.(cfg.column);

%% 平均とばらつき
S = describeData(x, Confidence=cfg.confidence);
percent = 100*cfg.confidence;
fprintf("回数           %d（欠け %d）\n", S.n, S.nMissing)
fprintf("平均           %.4f %s\n", S.mean, cfg.unit)
fprintf("標準偏差       %.4f %s（%g%% 信頼区間 %.4f〜%.4f）\n", S.std, cfg.unit, percent, S.stdLow, S.stdHigh)
fprintf("標準誤差       %.4f %s\n", S.se, cfg.unit)
fprintf("平均の区間     %.4f〜%.4f %s（t 分布、%g%%）\n", S.meanLow, S.meanHigh, cfg.unit, percent)
fprintf("               %.4f〜%.4f %s（ブートストラップ）\n", S.bootLow, S.bootHigh, cfg.unit)
fprintf("報告の例       (%.4f ± %.4f) %s（平均 ± %g%% 信頼区間の半分の幅、n = %d）\n", ...
    S.mean, S.meanHigh - S.mean, cfg.unit, percent, S.n)

%% 飛び離れた値
outliers = findOutliers(x);
if isempty(outliers)
    fprintf("\n飛び離れた値：なし\n")
else
    fprintf("\n飛び離れた値：%d 個。測定の記録を確かめてください。\n", height(outliers))
    disp(outliers)
end

%% 何回測ればよいか
halfWidth = cfg.targets(:);
R = table(halfWidth, requiredCount(S.std, halfWidth, cfg.confidence), ...
    VariableNames=["halfWidth" "count"]);
fprintf("\n平均の区間を ± halfWidth にするのに要る回数（標準偏差 %.4f のとき）\n", S.std)
disp(R)

%% 区間の意味を確かめる
C = simulateCoverage(S.n, 100000, cfg.confidence);
fprintf("%d 回の測定を 10 万組まねて、区間が本当の平均をふくんだ割合\n", S.n)
disp(C)

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(S, fullfile(cfg.resultFolder, "summary.csv"))
writetable(R, fullfile(cfg.resultFolder, "required_count.csv"))
fig = plotSpread(x, S, cfg.step, cfg.label);
exportgraphics(fig, fullfile(cfg.resultFolder, "spread.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "spread.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
