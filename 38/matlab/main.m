%% 棒の熱の伝わり方を、いろいろな端の条件と方法で計算する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」
%
%   1. 両端の温度を保った棒を計算し、手で解いた式・pdepe とくらべる
%   2. 右の端を断熱にしたとき、まわりへ熱が逃げるときも計算する
%   3. 点の数・時間の刻みを変えて、ずれがどう小さくなるかを調べる
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の問題で使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
p.length  = 0.1;                                    % 棒の長さ [m]
p.alpha   = 1e-4;                                   % 熱拡散率 [m^2/s]（熱伝導率 ÷（密度 × 比熱））
p.initial = 20;                                     % はじめの温度 [℃]
p.left    = struct("type", "temperature", "value", 100);
p.right   = struct("type", "temperature", "value", 20);
insulated  = struct("type", "insulated");
convection = struct("type", "convection", "hOverK", 20, "ambient", 20);   % 熱伝達率 ÷ 熱伝導率 [1/m]

cfg.nodes     = 21;                                 % 点の数
cfg.timeStep  = 0.1;                                % 時間の刻み [s]
cfg.times     = [10 30 60 120];                     % 図と表に出す時刻 [s]
cfg.nodeList  = [11 21 41 81];                      % 点の数を変えるとき
cfg.stepList  = [5 2 1 0.5 0.2 0.1 0.05];           % 時間の刻みを変えるとき [s]
cfg.resultFolder = "results";

%% 1. 両端の温度を保つ
R = solveHeat(p, max(cfg.times), Nodes=cfg.nodes, TimeStep=cfg.timeStep, Method="explicit", SaveEvery=1);
[~, columns] = min(abs(R.t' - cfg.times), [], 1);   % 記録した時刻のうち、いちばん近い所
cfg.times = R.t(columns);
exact = exactHeat(p, R.x, cfg.times);
byPdepe = solveHeatPdepe(p, linspace(0, p.length, 201), [0 cfg.times]);
middle = (cfg.nodes + 1)/2;
center = table(cfg.times', R.T(middle, columns)', exact(middle, :)', byPdepe(101, 2:end)', ...
    max(abs(R.T(:, columns) - exact))', VariableNames=["time_s" "explicit" "byHand" "pdepe" "maxError"]);
fprintf("真ん中の温度 [℃]（r = %.2f）\n", R.r)
disp(center)

%% 2. 右の端の条件を変える
q = p;
q.right = insulated;
Q = solveHeat(q, 600, Nodes=cfg.nodes, TimeStep=cfg.timeStep, Method="explicit");
atEnd = Q.T(end, :);
fprintf("断熱：右の端が 60 ℃になるのは %.1f 秒後、90 ℃になるのは %.1f 秒後\n", ...
    Q.t(find(atEnd >= 60, 1)), Q.t(find(atEnd >= 90, 1)))
q.right = convection;
Q = solveHeat(q, 600, Nodes=cfg.nodes, TimeStep=1, Method="crank-nicolson");
reference = solveHeatPdepe(q, linspace(0, p.length, 201), [0 60 600]);
fprintf("まわりへ逃げる：右の端は 60 秒後 %.2f ℃（pdepe %.2f ℃）、600 秒後 %.2f ℃（pdepe %.2f ℃）\n\n", ...
    Q.T(end, Q.t == 60), reference(end, 2), Q.T(end, end), reference(end, 3))

%% 3. 細かさとずれ（10 秒後の、いちばん大きいずれ）
for k = numel(cfg.nodeList):-1:1
    n = cfg.nodeList(k);
    dx = p.length/(n - 1);
    S = solveHeat(p, 10, Nodes=n, TimeStep=0.4*dx^2/p.alpha, SaveEvery=10, Method="explicit");   % r = 0.4 にそろえる
    nodeError(k, 1) = max(abs(S.T(:, end) - exactHeat(p, S.x, 10)));
end
byNodes = table(cfg.nodeList', nodeError, VariableNames=["nodes" "maxError"]);
disp(byNodes)

quiet = warning("off", "solveHeat:overshoot");      % わざと悪い始め方もするので、警告を止めておく
fine = 201;
stepError = zeros(numel(cfg.stepList), 3);
for k = 1:numel(cfg.stepList)
    common = {"Nodes", fine, "TimeStep", cfg.stepList(k), "SaveEvery", 10};
    S1 = solveHeat(p, 10, common{:}, Method="implicit");
    S2 = solveHeat(p, 10, common{:}, Method="crank-nicolson");
    S3 = solveHeat(p, 10, common{:}, Method="crank-nicolson", SoftStart=false);
    last = [S1.T(:, end) S2.T(:, end) S3.T(:, end)];
    stepError(k, :) = max(abs(last - exactHeat(p, S1.x, 10)));
end
warning(quiet)
study = array2table([cfg.stepList' stepError], VariableNames=["timeStep" "implicit" "crankNicolson" "noSoftStart"]);
disp(study)
longest = (p.length/(fine - 1))^2/(2*p.alpha);
fprintf("点が %d 個のとき、陽解法で使える刻みは %.5f 秒まで\n", fine, longest)

%% 4. 残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writematrix([NaN R.t; R.x R.T], fullfile(cfg.resultFolder, "temperature.csv"))   % 1 行目が時刻、1 列目が場所
writetable(center, fullfile(cfg.resultFolder, "center.csv"))
writetable(byNodes, fullfile(cfg.resultFolder, "error_by_nodes.csv"))
writetable(study, fullfile(cfg.resultFolder, "error_by_timestep.csv"))
fig = plotHeat(R, exact, cfg.times, study, longest);
exportgraphics(fig, fullfile(cfg.resultFolder, "heat.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "heat.png"), Resolution=300)
fprintf("%s に保存しました。\n", cfg.resultFolder)
