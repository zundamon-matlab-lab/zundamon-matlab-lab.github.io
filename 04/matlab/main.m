%% Simulink のモーターのモデルを組み立てて、式の答えとくらべる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」
%
%   J × (回転の速さの増え方) = T − b × (回転の速さ)
%
%   1. 動画と同じ Simulink のモデルを、プログラムで組み立てて保存する（ブレーキなし・ありの2つ）
%   2. 数（トルク・慣性モーメント・ブレーキ）を変えて動かす
%   3. 手で解いた式・ode45・オイラー法とくらべて、モデルのつなぎまちがいがないかを確かめる
%   4. 表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。自分のモーターで使うときは「設定」を書きかえる。
%         できたモデルは open_system("results/motor_brake.slx") で開いて、中を見られる。
% 必要なもの：MATLAB と Simulink の R2021a 以降。ほかのツールボックスは使わない。

clearvars
close all

%% 設定
cfg.torque       = 1;             % モーターが軸を回すトルク T [N·m]（ずっと一定と仮定）
cfg.inertia      = 0.01;          % 回る部分の慣性モーメント J [kg·m²]
cfg.brake        = 0.01;          % ブレーキの係数 b [N·m·s/rad]
cfg.compareJ     = [0.01 0.02];   % くらべる慣性モーメント [kg·m²]
cfg.stopTime     = 10;            % 終了時間 [s]
cfg.eulerStep    = 0.01;          % オイラー法で進める時間の幅 [s]
cfg.resultFolder = "results";     % 結果を入れるフォルダー（同じ名前の結果とモデルは上書きする）

if isempty(ver("simulink")) || ~license("test", "SIMULINK")
    error("main:noSimulink", "Simulink が見つかりません。Simulink なしの版は、無料で試したい人向けの zip にあります。")
end
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end

%% モデルを組み立てる
buildMotorModel("motor_free",  Folder=cfg.resultFolder, Brake=false);   % 動画の前半（ブレーキなし）
buildMotorModel("motor_brake", Folder=cfg.resultFolder);                % 動画の後半（ブレーキあり）

%% ブレーキなし・ありで動かす
p    = motorParameters(Torque=cfg.torque, Inertia=cfg.inertia, Brake=cfg.brake);
free = runMotorModel("motor_free",  p, cfg.stopTime);
brk  = runMotorModel("motor_brake", p, cfg.stopTime);
rpm  = @(w) w*60/(2*pi);
fprintf("ブレーキなし：%g 秒後 %.4f rad/s（%.0f rpm）\n", cfg.stopTime, free.w(end), rpm(free.w(end)))
fprintf("ブレーキあり：%g 秒後 %.4f rad/s（%.0f rpm）\n\n", cfg.stopTime, brk.w(end), rpm(brk.w(end)))

%% 計算のしかたをくらべる（手で解いた式とのずれ）
exactRhs = @(t, w) (p.T - p.b*w)/p.J;
[tOde, wOde] = ode45(exactRhs, [0 cfg.stopTime], p.w0);
[tEul, wEul] = motorEuler(p, cfg.stopTime, cfg.eulerStep);
fixed = runMotorModel("motor_brake", p, cfg.stopTime, Solver="ode1", FixedStep=cfg.eulerStep);

runs = {"Simulink（自動）",        brk.t,   brk.w
        "Simulink（ode1・固定）",  fixed.t, fixed.w
        "ode45（MATLAB）",         tOde,    wOde
        "オイラー法（MATLAB）",    tEul,    wEul};
method   = string(runs(:, 1));
steps    = cellfun(@numel, runs(:, 2)) - 1;
wEnd     = cellfun(@(w) w(end), runs(:, 3));
maxError = cellfun(@(t, w) max(abs(w - motorExact(p, t))), runs(:, 2), runs(:, 3));
solverTable = table(method, steps, wEnd, maxError, ...
    VariableNames=["method" "steps" "wEnd_rad_s" "maxError_rad_s"]);
disp(solverTable)

%% 慣性モーメント J を変えて動かす
nJ       = numel(cfg.compareJ);
curves   = cell(nJ, 1);
wEndJ    = zeros(nJ, 1);
tau      = zeros(nJ, 1);
errorJ   = zeros(nJ, 1);
for k = 1:nJ
    pk        = motorParameters(Torque=cfg.torque, Inertia=cfg.compareJ(k), Brake=cfg.brake);
    curves{k} = runMotorModel("motor_brake", pk, cfg.stopTime);
    wEndJ(k)  = curves{k}.w(end);
    tau(k)    = pk.J/pk.b;                     % 時定数：最後の速さの 63.2% に届くまでの時間
    errorJ(k) = max(abs(curves{k}.w - motorExact(pk, curves{k}.t)));
end
inertiaTable = table(cfg.compareJ(:), tau, wEndJ, errorJ, ...
    VariableNames=["J_kg_m2" "tau_s" "wEnd_rad_s" "maxError_rad_s"]);
disp(inertiaTable)

%% 図・表・設定を残す
fig = plotMotor(runs, curves, cfg.compareJ, p);
exportgraphics(fig, fullfile(cfg.resultFolder, "motor.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "motor.png"), Resolution=300)
print("-smotor_brake", "-dpng", "-r200", fullfile(cfg.resultFolder, "model_motor_brake.png"))   % モデルの図
writetable(solverTable,  fullfile(cfg.resultFolder, "solvers.csv"), Encoding="UTF-8")
writetable(inertiaTable, fullfile(cfg.resultFolder, "inertia.csv"), Encoding="UTF-8")
saveRunInfo(fullfile(cfg.resultFolder, "run_info.json"), cfg)
close_system(["motor_free" "motor_brake"], 0)      % もう保存してあるので、閉じるだけ
fprintf("モデル・表・図を %s に保存しました。\n", cfg.resultFolder)
