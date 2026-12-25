%% for とまとめた書き方の、答えと速さをくらべる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」
%
%   1. 測った電圧と電流から、電力をまとめて計算する（動画の例）
%   2. 3 つのお題を、for・まとめた書き方で計算し、同じ答えになるかと速さをくらべる
%   3. 一度に読めない大きなデータを、小分けにして集計する
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ（1 分くらいかかることがある）。
%         自分の計算をくらべるときは、vectorizationTasks.m にお題を足す。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.V            = [5.0 4.8 5.1 4.9 5.2];          % 電圧 [V]（5 回測った例）
cfg.I            = [0.10 0.12 0.09 0.11 0.10];     % 電流 [A]（同じ番目が同じ 1 回）
cfg.limit        = 0.5;                            % この電力 [W] をこえた回数を数える
cfg.sizes        = [1e3 1e4 1e5 1e6];              % 速さをくらべる点の数
cfg.bigCount     = 1e7;                            % 小分けの例の点の数
cfg.chunkSize    = 1e5;                            % 1 回に読む点の数
cfg.resultFolder = "results";

%% 電力をまとめて計算する
[P, S] = measuredPower(cfg.V, cfg.I, Limit=cfg.limit);
fprintf("1 回ごとの電力 [W]：%s\n", join(compose("%.4f", P'), "  "))
disp(S)

%% 書き方ごとの速さ（答えが同じかも確かめる）
rng(0, "twister")
tasks = vectorizationTasks();
parts = cell(numel(tasks), 1);
for k = 1:numel(tasks)
    parts{k} = compareSpeed(tasks(k), cfg.sizes);
end
T = vertcat(parts{:});
fprintf("%d 点のとき（ratio は、いちばん速い書き方の何倍か。時間はパソコンで変わる）\n", max(cfg.sizes))
disp(T(T.n == max(cfg.sizes), :))

%% 大きなデータを小分けにして集計する
% 例：0.1 ms ごとに測った電圧と電流（50 Hz でゆれる）から、電力を計算する
voltage = @(i) 5 + 0.20*sin(2*pi*50*1e-4*i);
current = @(i) 0.1 + 0.01*cos(2*pi*50*1e-4*i);
readPower = @(i) voltage(i).*current(i);
started = tic;
B = summarizeInChunks(readPower, cfg.bigCount, cfg.chunkSize);
fprintf("%d 点を %d 点ずつ集計（%.1f 秒）。一度に持つのは %.1f MB（全部なら 1 列で %.0f MB）\n", ...
    cfg.bigCount, cfg.chunkSize, toc(started), 8*cfg.chunkSize/1e6, 8*cfg.bigCount/1e6)
disp(B)

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(T, fullfile(cfg.resultFolder, "speed.csv"), Encoding="UTF-8")
fig = plotSpeed(T);
exportgraphics(fig, fullfile(cfg.resultFolder, "speed.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "speed.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
