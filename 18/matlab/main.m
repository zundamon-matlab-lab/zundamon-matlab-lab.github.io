%% 式を当てはめて、パラメーターを信頼区間つきで求める（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」
%
% data/motor.csv（DC モーターの回転の速さ）に、2 つの式を当てはめて比べる。
%   式 1（動画の式）：w = a (1 - exp(-t/tau))
%   式 2：電流が増えるまでの小さな遅れ tau2 も入れた式
% どちらも、いろいろな初めの値から探し、答えの 95% 信頼区間・残差・式の選び方の目安を出す。
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」と「式」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file         = fullfile("data", "motor.csv");
cfg.x            = "time";                   % 横軸の列の名前
cfg.y            = "speed";                  % 縦軸の列の名前
cfg.xText        = "時刻 [s]";
cfg.yText        = "回転の速さ [rad/s]";
cfg.confidence   = 0.95;
cfg.resultFolder = "results";

%% 式と、初めの値の候補（グラフを見て、ありそうな範囲をはさむように選ぶ）
% 式 1：p = [a tau]
model1  = @(p, t) p(1).*(1 - exp(-t./p(2)));
starts1 = startGrid([20 50 80], [0.1 0.5 2]);
% 式 2：p = [a tau1 tau2]
model2  = @(p, t) p(1).*(1 - (p(2).*exp(-t./p(2)) - p(3).*exp(-t./p(3)))./(p(2) - p(3)));
starts2 = startGrid([20 50 80], [0.3 1], [0.02 0.1]);

%% 読む
D = readtable(cfg.file);
x = D.(cfg.x);
y = D.(cfg.y);

%% 当てはめる
fit1 = fitModel(model1, x, y, starts1, Names=["a" "tau"], Confidence=cfg.confidence);
fit2 = fitModel(model2, x, y, starts2, Names=["a" "tau1" "tau2"], Confidence=cfg.confidence);
fits = {fit1, fit2};
names = ["式 1（時定数 1 つ）" "式 2（時定数 2 つ）"];
for k = 1:numel(fits)
    f = fits{k};
    fprintf("%s：初めの値 %d 組のうち %d 組が、いちばんよい答えに着いた\n", ...
        names(k), height(f.search), f.nSameAnswer)
    disp(f.parameters)
    fprintf("  残差の標準偏差 %.3f、残差の 2 乗の合計 %.3f、決定係数 %.4f\n\n", f.s, f.sse, f.r2)
end

%% 式を比べる
C = compareModels(fits, names);
fprintf("式の比べ方（aicc が小さい順）\n")
disp(C)

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(fit1.parameters, fullfile(cfg.resultFolder, "parameters_model1.csv"), WriteRowNames=true)
writetable(fit2.parameters, fullfile(cfg.resultFolder, "parameters_model2.csv"), WriteRowNames=true)
writetable(C, fullfile(cfg.resultFolder, "models.csv"), WriteRowNames=true, Encoding="UTF-8")
fig = plotFitModel(fits, names, x, y, cfg.xText, cfg.yText);
exportgraphics(fig, fullfile(cfg.resultFolder, "fit.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "fit.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
