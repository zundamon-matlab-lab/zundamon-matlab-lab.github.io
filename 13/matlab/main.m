%% 回路の部品の表から、電圧と電流をまとめて解く（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」
%
% data フォルダーの CSV（部品の名前・種類・つなぐ点・値）を読み、次のことをする。
%   1. 解ける回路かを確かめる（つながっていない点・電圧源だけの輪・おかしな値）
%   2. 連立方程式 A*x = b を自動で作り、A\b で解く
%   3. 答えを確かめる（残差・条件数・電力の合計）
%   4. 1 つの部品の値を変えて、電流の変わり方を調べる
%   5. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の回路で使うときは、CSV を作って、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.dataFolder   = "data";
cfg.circuits     = ["two_loops" "bridge"];   % 解く回路（CSV の名前。.csv は付けない）
cfg.sweepCircuit = "two_loops";              % 値を変えて調べる回路
cfg.sweepPart    = "V1";                     % 値を変える部品
cfg.sweepValues  = 0:20;                     % その値（V1 は電圧源なので [V]）
cfg.sweepLabel   = "左の電池の電圧 [V]";     % 図の横軸の名前
cfg.resultFolder = "results";

if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end

%% 回路を 1 つずつ解く
for name = cfg.circuits
    parts  = readParts(cfg.dataFolder, name);
    result = solveCircuit(parts);
    fprintf("\n===== %s =====\n", name)
    disp(result.nodes)
    disp(result.parts)
    fprintf("残差（相対）%.1e、条件数 %.3g、電力の合計 %.1e W\n", ...
        result.info.relativeResidual, result.info.conditionNumber, result.powerBalance)
    writetable(result.nodes, fullfile(cfg.resultFolder, name + "_nodes.csv"))
    writetable(result.parts, fullfile(cfg.resultFolder, name + "_parts.csv"))
end

%% 動画の答え（網目電流）と見くらべる
mesh = solveLinearSystem([5 -3; -3 7], [10; -5]);
fprintf("\n動画の式の答え：I1 = %.4f A、I2 = %.4f A、真ん中 %.4f A\n", mesh, mesh(1) - mesh(2))

%% 1 つの部品の値を変える
parts = readParts(cfg.dataFolder, cfg.sweepCircuit);
S = sweepPart(parts, cfg.sweepPart, cfg.sweepValues);
writetable(S, fullfile(cfg.resultFolder, "sweep.csv"))
fig = plotCircuitStudy(solveCircuit(parts), S, XLabel=cfg.sweepLabel);
exportgraphics(fig, fullfile(cfg.resultFolder, "circuit.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "circuit.png"), Resolution=300)
fprintf("%s に表と図を保存しました。\n", cfg.resultFolder)

function parts = readParts(folder, name)
% つなぐ点の名前が数字だけでも文字として読む（"0" と 0 を区別しないため）
file = fullfile(folder, name + ".csv");
opts = detectImportOptions(file);
opts = setvartype(opts, ["name" "type" "from" "to"], "string");
opts = setvartype(opts, "value", "double");
parts = readtable(file, opts);
end
