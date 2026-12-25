%% 相関係数を、確からしさ・外れた点・ほかの量の影響まで調べる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 22本目「散布図と相関係数」
%
% data/solar.csv（日射の強さ・発電電力・気温を 15 回測った例）で、次のことをする。
%   1. 全部の組の相関係数を、信頼区間・p 値・順位相関と一緒に表にする
%   2. 気温と発電電力の相関から、日射の強さの影響を取り除く（偏相関）
%   3. 1 点だけ外れた値があると、相関係数がどれだけ変わるかを調べる
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file         = fullfile("data", "solar.csv");
cfg.columns      = ["irradiance" "power" "temperature"];           % 調べる列
cfg.labels       = ["日射の強さ [W/m^2]" "発電電力 [W]" "気温 [℃]"];  % 図に出す名前
cfg.confidence   = 0.95;
cfg.resultFolder = "results";

%% 読む
D = readtable(cfg.file);
D = D(:, cfg.columns);

%% 全部の組の相関係数
C = correlationTable(D, Confidence=cfg.confidence);
fprintf("相関係数の表（low・high は r の %g%% 信頼区間、rho は順位相関）\n", 100*cfg.confidence)
disp(C)

%% 日射の強さの影響を取り除く
G = D.irradiance;
P = D.power;
T = D.temperature;
[rPartial, pPartial] = partialCorrelation(P, T, G);
rRaw = C.r(C.var1 == "power" & C.var2 == "temperature");
fprintf("発電電力と気温の相関係数                 %.4f\n", rRaw)
fprintf("日射の強さの影響を取り除いた偏相関       %.4f（p = %.2f）\n\n", rPartial, pPartial)

%% 外れた点の影響：8 回目だけ影がかかって 40 W になったとする
shaded = P;
shaded(8) = 40;
data = {P, shaded};
label = ["もとのデータ"; "8 回目が 40 W"];
[r, low, high, rho] = deal(zeros(2, 1));
for k = 1:2
    c = correlationTable(table(G, data{k}));
    r(k) = c.r;
    rho(k) = c.rho;
    [low(k), high(k)] = bootstrapCorrelation(G, data{k}, Confidence=cfg.confidence);
end
fprintf("外れた点があるとき（low・high はブートストラップの区間）\n")
disp(table(r, low, high, rho, RowNames=label))
L = leaveOneOut(G, shaded);
fprintf("点を 1 つずつ外したときの変わり方（大きい順に 3 つ）\n")
disp(L(1:3, :))

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(C, fullfile(cfg.resultFolder, "correlation.csv"))
writetable(L, fullfile(cfg.resultFolder, "leave_one_out.csv"))
fig = plotScatterMatrix(D, cfg.labels);
exportgraphics(fig, fullfile(cfg.resultFolder, "scatter_matrix.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "scatter_matrix.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
