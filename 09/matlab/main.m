%% DCモーターの微分方程式を ode45 で解き、答えを信じてよいかまで確かめる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」
%
%   L di/dt = V − R i − K w      （電流 i [A]）
%   J dw/dt = K i − b w          （回転の速さ w [rad/s]）
%
%   1. 電圧をかけてから 3 秒間を解く。電流のいちばん大きい所は、記録の点の間も正確に求める（イベント）
%   2. 刻みの細かさ（許容値）を変えても、答えが動かないかを確かめる
%   3. エネルギーの出入りが合うかを確かめる（答えを知らない式でも使える確かめ方）
%   4. 慣性モーメント・電圧を変えてくらべ、決めた速さに届くまでの時間を表にする
%   5. L がとても小さいとき（スティッフな式）に、ode45 と ode15s の手間をくらべる
%   6. 表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。自分のモーターで使うときは「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.voltage      = 10;                    % かける電圧 V [V]
cfg.R            = 1;                     % 抵抗 [Ω]
cfg.L            = 0.05;                  % インダクタンス [H]
cfg.K            = 0.1;                   % トルクと逆起電力の係数 [N·m/A] = [V·s/rad]
cfg.J            = 0.01;                  % 慣性モーメント [kg·m²]
cfg.b            = 0.01;                  % ブレーキの係数 [N·m·s/rad]
cfg.stopTime     = 3;                     % どこまで解くか [s]
cfg.relTol       = 1e-6;                  % 1歩ごとのずれの許容値（ode45 の既定は 1e-3）
cfg.tolerances   = [1e-3 1e-4 1e-6 1e-8]; % 確かめに使う許容値
cfg.compareJ     = [0.01 0.02 0.04];      % くらべる慣性モーメント [kg·m²]
cfg.compareV     = [5 10 20];             % くらべる電圧 [V]
cfg.reachRatio   = 0.95;                  % 最後の速さの何割に届いた時刻を調べるか
cfg.stiffL       = 5e-5;                  % スティッフな例のインダクタンス [H]
cfg.resultFolder = "results";             % 結果を入れるフォルダー

motor = motorModel(R=cfg.R, L=cfg.L, K=cfg.K, J=cfg.J, b=cfg.b);

%% 解く
run = simulateMotor(motor, cfg.voltage, cfg.stopTime, RelTol=cfg.relTol);
fprintf("%g 秒後：電流 %.3f A、回転の速さ %.2f rad/s\n", cfg.stopTime, run.data.i(end), run.data.w(end))
fprintf("電流の最大（始動電流）：%.3f A（%.4f 秒）\n", run.peak.i, run.peak.t)
[iSteady, wSteady] = motor.steady(cfg.voltage);
fprintf("ずっと待ったとき：電流 %.3f A、回転の速さ %.2f rad/s\n", iSteady, wSteady)
fprintf("時定数：速い方 %.3f 秒、おそい方 %.3f 秒\n\n", motor.timeConstants)

%% 許容値を変えて、答えが動かないか
tolTable = checkTolerance(motor, cfg.voltage, cfg.stopTime, cfg.tolerances);
disp(tolTable)

%% エネルギーの出入り
energyTable = table(["電源から入った"; "抵抗の熱"; "ブレーキの熱"; "回転のエネルギー"; "コイルのエネルギー"; "合わない分"], ...
    [run.energy.input; run.energy.resistor; run.energy.brake; run.energy.kinetic; run.energy.magnetic; run.energy.error], ...
    VariableNames=["item" "energy_J"]);
disp(energyTable)

%% 条件を変えてくらべる（条件ごとに motorModel を作り直す）
nJ = numel(cfg.compareJ);
nV = numel(cfg.compareV);
J  = [cfg.compareJ(:); repmat(cfg.J, nV, 1)];
V  = [repmat(cfg.voltage, nJ, 1); cfg.compareV(:)];
n  = nJ + nV;
[peakCurrent, peakTime, reachTime, finalSpeed] = deal(nan(n, 1));
runs = cell(n, 1);
for k = 1:n
    m = motorModel(R=cfg.R, L=cfg.L, K=cfg.K, J=J(k), b=cfg.b);
    [~, wSteady] = m.steady(V(k));
    runs{k} = simulateMotor(m, V(k), cfg.stopTime, RelTol=cfg.relTol, WatchSpeed=cfg.reachRatio*wSteady);
    peakCurrent(k) = runs{k}.peak.i;
    peakTime(k)    = runs{k}.peak.t;
    reachTime(k)   = runs{k}.reachTime;
    finalSpeed(k)  = wSteady;
end
caseTable = table(V, J, peakCurrent, peakTime, finalSpeed, reachTime, VariableNames= ...
    ["V" "J_kg_m2" "peakCurrent_A" "peakTime_s" "steadySpeed_rad_s" "time_to_" + 100*cfg.reachRatio + "pct_s"]);
disp(caseTable)

%% L がとても小さいとき：ode45 と ode15s の歩数
stiffMotor = motorModel(R=cfg.R, L=cfg.stiffL, K=cfg.K, J=cfg.J, b=cfg.b);
solver = ["ode45"; "ode15s"];
[steps, wEnd] = deal(zeros(2, 1));
for k = 1:2
    s = simulateMotor(stiffMotor, cfg.voltage, cfg.stopTime, RelTol=1e-4, Solver=solver(k));
    steps(k) = s.steps;
    wEnd(k)  = s.data.w(end);
end
exactEnd   = exactMotor(stiffMotor, cfg.voltage, cfg.stopTime);
stiffTable = table(solver, steps, wEnd, abs(wEnd - exactEnd.w), ...
    VariableNames=["solver" "steps" "wEnd_rad_s" "error_rad_s"]);
disp(stiffTable)

%% 図・表・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
fig = plotMotorRuns(run, runs(1:nJ), "J = " + cfg.compareJ + " kg·m²", exactMotor(motor, cfg.voltage, run.data.t));
exportgraphics(fig, fullfile(cfg.resultFolder, "motor.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "motor.png"), Resolution=300)
writetable(run.data,    fullfile(cfg.resultFolder, "waveform.csv"),  Encoding="UTF-8")
writetable(tolTable,    fullfile(cfg.resultFolder, "tolerance.csv"), Encoding="UTF-8")
writetable(energyTable, fullfile(cfg.resultFolder, "energy.csv"),    Encoding="UTF-8")
writetable(caseTable,   fullfile(cfg.resultFolder, "cases.csv"),     Encoding="UTF-8")
saveRunInfo(fullfile(cfg.resultFolder, "run_info.json"), cfg)
fprintf("表・図・設定を %s に保存しました。\n", cfg.resultFolder)
