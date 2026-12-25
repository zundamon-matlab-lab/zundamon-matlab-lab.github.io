%% 測ったデータから論文の図と表まで、全部を作り直す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
%
%   s1 データを読む → s2 モデルの数を求める（同定） → s3 Simulink のモデルで確かめて直す
%   → s4 PI 制御を設計する → s5 ばらつきの中で何度も動かす → s6 論文の図と表
%   → s7 Simulink の答えを、自分で書いた RK4 の計算とくらべる
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%   Simulink のモデル（motor_v1・motor_v2・speed_pi）は、models フォルダーになければ、プログラムで組み立てる。
%   動画を見て自分で組み立てたモデルを同じ名前で models に置くと、そちらを使う。
%   結果は results に入る（前の結果は上書きする）。
% 必要なもの：MATLAB と Simulink の R2021a 以降。ほかのツールボックスは使わない。

clearvars
close all

%% 設定
cfg.r_rad        = 209.44;               % 目標の速さ [rad/s]（2000 rpm）
cfg.t_ref        = 0.1;                  % 目標を変える時刻 [s]
cfg.TL           = 0.01;                 % 負荷のトルク [N·m]
cfg.t_load       = 0.4;                  % 負荷をかける時刻 [s]
cfg.Vmax         = 12;                   % 使える電圧 [V]
cfg.stopTime     = 0.8;                  % 制御のシミュレーションの終了時間 [s]
cfg.spec         = struct("rise", 0.05, "os", 5, "ts", 0.15, "drop", 3, "rec", 0.1);  % 要求仕様（どれも以下）
cfg.L_catalog    = 1.0e-3;               % インダクタンス（カタログの値）[H]
cfg.lam          = 0.01;                 % 選んだ設計の時定数 λ [s]
cfg.lams         = [0.005 0.0075 0.01 0.015 0.02 0.03];   % くらべる λ [s]
cfg.spread       = [0.05 0.03 0.10];     % 部品のばらつき（R・K・J の標準偏差、割合）
cfg.nMonteCarlo  = 100;                  % ばらつきの計算の回数
cfg.J_scale      = [1 1.2 1.3 1.35 1.5 2];                % J だけを何倍にするか
cfg.maxStep      = 1e-4;                 % Simulink の刻みの上限 [s]（評価の細かさになる）
cfg.relTol       = 1e-4;                 % Simulink が1歩ごとに許すずれ（割合）
cfg.plotEvery    = 10;                   % 図の「測った値」の点を、何点に1つ描くか
cfg.rebuildModels = false;               % true にすると、models の3つのモデルを組み立て直す（上書き）

if isempty(ver("simulink")) || ~license("test", "SIMULINK")
    error("main:noSimulink", "Simulink が見つかりません。Simulink なしの版（main_nosim）は、無料で試したい人向けの zip にあります。")
end
addpath("models")
if ~isfolder("results")
    mkdir("results")
end

%% Simulink のモデルを用意する
prepare_models(cfg.rebuildModels)
for name = ["motor_v1" "motor_v2" "speed_pi"]
    print("-s" + name, "-dpng", "-r200", "results/model_" + name + ".png")     % モデルの図
end

%% データから図と表まで
s1_data          % データを読む
s2_identify      % 同定
s3_validate      % 確かめて直す
s4_design        % 設計
s5_robust        % ばらつき
s6_figures       % 図と表
s7_compare       % RK4 の計算とくらべる

%% 使った設定とソフトの版を残す
save_run_info("results/run_info.json", cfg)
close_system(["motor_v1" "motor_v2" "speed_pi"], 0)
fprintf("\n図・表・設定を results に保存しました。モデルは models にあります。\n")
