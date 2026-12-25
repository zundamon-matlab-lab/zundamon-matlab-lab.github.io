%% PID制御でモーターの回転の速さを合わせ、ゲインを自動で選ぶ（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」
%
%   1. 動画の P → PI → PID → 電圧の上限 → ワインドアップ対策 を、1つの関数の設定を変えてくらべ、表にする
%   2. 目標を途中で変える・負荷をかける・円板をつけて重くする
%   3. 測定のばらつきと、モーターの重さの違いも考えて、ゲインを自動で選ぶ
%   4. 同じ制御を Simulink のモデル（プログラムで組み立てる）でも動かし、同じ答えになるかを確かめる
%   5. 表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。自分のモーターで使うときは「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。4 だけ Simulink を使う（なければ飛ばす）。ほかのツールボックスは使わない。

clearvars
close all

%% 設定
cfg.motor = struct("R", 1, "L", 0.05, "K", 0.1, "J", 0.01, "b", 0.01);  % 抵抗・インダクタンス・係数・慣性モーメント・ブレーキ
cfg.gains = struct("Kp", 10, "Ki", 50, "Kd", 0.2);                       % 動画のゲイン
cfg.target       = 40;         % 目標 [rad/s]（約 382 rpm）
cfg.voltageLimit = 24;         % 電圧の上限 [V]（下限は、マイナスにした値）
cfg.sampleTime   = 1e-3;       % 制御の間隔 [s]
cfg.stopTime     = 2;          % 終了時間 [s]
cfg.loadTorque   = 0.2;        % 負荷のトルク [N·m]
cfg.discInertia  = 0.02;       % つける円板の慣性モーメント [kg·m²]
cfg.noise        = 0.2;        % 速さを測るときのばらつき（標準偏差）[rad/s]
cfg.inertiaScale = [0.7 1 1.5];% ゲインを選ぶときに考える、モーターの重さの違い（倍）
cfg.resultFolder = "results";  % 結果を入れるフォルダー

base = {"SampleTime", cfg.sampleTime, "StopTime", cfg.stopTime};
g    = cfg.gains;

%% 動画の順に、1つずつ足してくらべる
Pgain  = struct("Kp", g.Kp, "Ki", 0,    "Kd", 0);
PIgain = struct("Kp", g.Kp, "Ki", g.Ki, "Kd", 0);
cases = {"P（上限なし）",             Pgain,  Inf,              "none"
         "PI（上限なし）",            PIgain, Inf,              "none"
         "PID（上限なし）",           g,      Inf,              "none"
         "PID・上限あり・対策なし",   g,      cfg.voltageLimit, "none"
         "PID・上限あり・対策あり",   g,      cfg.voltageLimit, "conditional"};
n = height(cases);
runs = cell(n, 1);
for k = 1:n
    runs{k} = simulatePid(cfg.motor, cases{k, 2}, base{:}, Reference=cfg.target, ...
        VoltageLimit=cases{k, 3}, AntiWindup=cases{k, 4}, MotorStep="euler");
    row = struct2table(stepMetrics(runs{k}.t, runs{k}.w, cfg.target));
    row.maxVoltage_V = max(abs(runs{k}.V));
    if k == 1, metricTable = row; else, metricTable = [metricTable; row]; end %#ok<AGROW>
end
metricTable = addvars(metricTable, string(cases(:, 1)), Before=1, NewVariableNames="case");
disp(metricTable)

%% 目標の変化・負荷・重い円板
limit   = {"VoltageLimit", cfg.voltageLimit, "AntiWindup", "clamping"};
moving  = simulatePid(cfg.motor, g, limit{:}, Reference=[0 40; 1 60; 2 20], StopTime=3, SampleTime=cfg.sampleTime);
loaded  = simulatePid(cfg.motor, g, limit{:}, Reference=cfg.target, Load=[0 0; 2 cfg.loadTorque], StopTime=4, SampleTime=cfg.sampleTime);
heavy   = cfg.motor;
heavy.J = cfg.motor.J + cfg.discInertia;
disc    = simulatePid(heavy, g, limit{:}, base{:}, Reference=cfg.target);
loadM   = stepMetrics(loaded.t, loaded.w, cfg.target, LoadTime=2);
discM   = stepMetrics(disc.t, disc.w, cfg.target);
fprintf("負荷 %.1f N·m：いちばん下がった所 %.2f rad/s（%.2f%%）\n", cfg.loadTorque, cfg.target*(1 - loadM.drop/100), loadM.drop)
fprintf("円板つき（J = %.2f）：90%% に届くまでが %.2f 秒、行き過ぎ %.2f%%\n\n", heavy.J, discM.rise, discM.overshoot)

%% ゲインを自動で選ぶ（測定のばらつきと、重さの違いも入れる）
rng(0, "twister")                          % 測定のばらつきの乱数。毎回同じにする
[tuned, costTable, converged] = tunePid(cfg.motor, g, Target=cfg.target, VoltageLimit=cfg.voltageLimit, ...
    SampleTime=cfg.sampleTime, Load=cfg.loadTorque, Noise=cfg.noise, InertiaScale=cfg.inertiaScale);
fprintf("選ばれたゲイン：Kp = %.3g、Ki = %.3g、Kd = %.3g\n", tuned.Kp, tuned.Ki, tuned.Kd)
if ~converged, disp("（回数の上限で止まったので、まだよくなるかもしれません）"), end
disp(costTable)

%% Simulink のモデルと同じ答えになるか
if ~isempty(ver("simulink")) && license("test", "SIMULINK")
    if ~isfolder(cfg.resultFolder), mkdir(cfg.resultFolder), end
    buildPidModel("pid_motor_model", Folder=cfg.resultFolder);
    checkTable = compareWithSimulink("pid_motor_model", cfg.motor, g, cfg.sampleTime, cfg.voltageLimit);
    print("-spid_motor_model", "-dpng", "-r200", fullfile(cfg.resultFolder, "model_pid.png"))   % モデルの図
    close_system("pid_motor_model", 0)
    disp(checkTable)
    writetable(checkTable, fullfile(cfg.resultFolder, "simulink_check.csv"), Encoding="UTF-8")
else
    disp("Simulink がないので、モデルとの比較を飛ばしました。")
end

%% 図・表・設定を残す
if ~isfolder(cfg.resultFolder), mkdir(cfg.resultFolder), end
noisy = [{"Reference", cfg.target, "Load", [0 0; 1 cfg.loadTorque], "Noise", cfg.noise}, base, limit];
rng(1, "twister")
byHand = simulatePid(cfg.motor, g, noisy{:});
rng(1, "twister")
byCode = simulatePid(cfg.motor, tuned, noisy{:}, DerivativeFilter=5e-3);
fig = plotPid(runs(3:5), string(cases(3:5, 1)), {byHand; byCode}, ["動画のゲイン" "自動で選んだゲイン"], cfg.target);
exportgraphics(fig, fullfile(cfg.resultFolder, "pid.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "pid.png"), Resolution=300)
writetable(metricTable, fullfile(cfg.resultFolder, "metrics.csv"), Encoding="UTF-8")
writetable(costTable,   fullfile(cfg.resultFolder, "tuning.csv"),  Encoding="UTF-8")
writetable(moving,      fullfile(cfg.resultFolder, "moving_target.csv"), Encoding="UTF-8")
saveRunInfo(fullfile(cfg.resultFolder, "run_info.json"), cfg, tuned)
fprintf("表・図・設定を %s に保存しました。\n", cfg.resultFolder)
