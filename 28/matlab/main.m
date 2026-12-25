%% 測った値のばらつきが、計算の結果にどう伝わるかを調べる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 28本目「誤差の伝わり方を調べる」
%
% 電圧と電流から抵抗を求める例（R = V / I）で、次のことをする。
%   1. 結果の標準偏差を、線形の近似とモンテカルロ法（乱数）の両方で求める
%   2. どの測定が効いているか、良くするならどれかを表にする
%   3. 動画のほかの例（足し算・引き算・2 乗・ばらつきが大きいとき）も、同じ関数で計算する
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の計算で使うときは、下の「設定」の式・値・標準偏差を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.formula      = @(V, I) V./I;             % 計算の式（点つきで書く）
cfg.names        = ["電圧 V" "電流 I"];
cfg.values       = [5 0.1];                  % 測った値 [V]、[A]
cfg.stds         = [0.02 0.001];             % それぞれの標準偏差 [V]、[A]
cfg.unit         = "Ω";
cfg.label        = "抵抗 [Ω]";
cfg.samples      = 100000;                   % モンテカルロ法のくり返しの数
cfg.resultFolder = "results";

%% 結果のばらつき
r = propagateUncertainty(cfg.formula, cfg.values, cfg.stds, Names=cfg.names, Samples=cfg.samples);
fprintf("線形の近似      値 %.4f、標準偏差 %.4f\n", r.value, r.std)
fprintf("モンテカルロ法  平均 %.4f、標準偏差 %.4f、真ん中の %g%% は %.2f〜%.2f\n", ...
    r.mcMean, r.mcStd, 100*r.confidence, r.mcLow, r.mcHigh)
if r.linearOk
    fprintf("2 つは合っている。報告の例：%s（± は標準偏差）\n\n", formatUncertainty(r.value, r.std, cfg.unit))
else
    fprintf("2 つが合っていない。モンテカルロ法の範囲を使う\n\n")
end

%% どの測定が効いているか
fprintf("どの測定が効いているか（share の大きいものから良くする）\n")
disp(r.budget)

%% 動画のほかの例
cases = {
    "長さの和 L1+L2",     @(a, b) a + b,    [10 20], [0.3 0.4],   eye(2)
    "長さの差 L2-L1",     @(a, b) b - a,    [10 20], [0.3 0.4],   eye(2)
    "電力 V^2/50",        @(V) V.^2/50,     5,       0.02,        1
    "V1×V2/50（別々）",   @(a, b) a.*b/50,  [5 5],   [0.02 0.02], eye(2)
    "V1×V2/50（相関 1）", @(a, b) a.*b/50,  [5 5],   [0.02 0.02], ones(2)
    "抵抗（電流が 10%）", @(V, I) V./I,     [5 0.1], [0.02 0.01], eye(2)
    };
n = size(cases, 1);
[value, linearStd, mcMean, mcStd] = deal(zeros(n, 1));
linearOk = false(n, 1);
for k = 1:n
    q = propagateUncertainty(cases{k, 2}, cases{k, 3}, cases{k, 4}, ...
        Correlation=cases{k, 5}, Samples=cfg.samples);
    value(k) = q.value;
    linearStd(k) = q.std;
    mcMean(k) = q.mcMean;
    mcStd(k) = q.mcStd;
    linearOk(k) = q.linearOk;
end
E = table(value, linearStd, mcMean, mcStd, linearOk, RowNames=[cases{:, 1}]);
fprintf("動画のほかの例\n")
disp(E)

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(r.budget, fullfile(cfg.resultFolder, "budget.csv"), WriteRowNames=true, Encoding="UTF-8")
writetable(E, fullfile(cfg.resultFolder, "examples.csv"), WriteRowNames=true, Encoding="UTF-8")
fig = plotUncertainty(r, cfg.label);
exportgraphics(fig, fullfile(cfg.resultFolder, "uncertainty.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "uncertainty.png"), Resolution=300)
q = propagateUncertainty(cfg.formula, [5 0.1], [0.02 0.01], Names=cfg.names, Samples=cfg.samples);
fig = plotUncertainty(q, cfg.label);         % ばらつきが大きいとき（表の最後の例）
exportgraphics(fig, fullfile(cfg.resultFolder, "uncertainty_large.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
