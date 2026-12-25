function build_speed_pi(name)
%BUILD_SPEED_PI PI 制御でモーターを回すモデルを組み立てる（speed_pi）
%   目標（Step）→ 引き算 → PID Controller（PI・±Vmax・clamping）→ DC motor → 速さ → 引き算へ戻す
%   負荷のトルク（Step）を途中でかける。保存は prepare_models がする。
%   数は r_rad・t_ref・TL・t_load・Vmax・P・I と、モーターの変数で書く。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    name (1,1) string {mustBeValidVariableName}
end

new_system(name, "Model")
add_motor(name, true, true)
set_param(name + "/DC motor", "Position", [345 95 465 175])         % 場所は [左 上 右 下]
put = @(source, block, place, varargin) add_block("simulink/" + source, name + "/" + block, "Position", place, varargin{:});
% Step の設定名は R2026a で InitialValue・FinalValue になったが、前の名前（Before・After）もそのまま使える
put("Sources/Step", "Target", [30 100 60 130],  "Time", "t_ref",  "Before", "0", "After", "r_rad")
put("Sources/Step", "Load",   [200 185 230 215], "Time", "t_load", "Before", "0", "After", "TL")
put("Math Operations/Sum", "Error", [115 105 135 125], "Inputs", "|+-", "ShowName", "off")
put("Continuous/PID Controller", "PID Controller", [190 92 245 138], ...
    "Controller", "PI", "Form", "Parallel", "P", "P", "I", "I", ...
    "LimitOutput", "on", "UpperSaturationLimit", "Vmax", "LowerSaturationLimit", "-Vmax", ...
    "AntiWindupMode", "clamping")
put("Sinks/Scope", "Scope", [570 100 600 130])
record = {"SaveFormat", "Timeseries", "VariableName"};            % 結果を MATLAB へ渡すブロック（out.w_sim など）
put("Sinks/To Workspace", "Speed log",   [570 30 650 60],   record{:}, "w_sim")
put("Sinks/To Workspace", "Voltage log", [345 30 425 60],   record{:}, "u_sim")
put("Sinks/To Workspace", "Current log", [570 140 650 170], record{:}, "i_sim")
pairs = ["Target/1" "Error/1"; "Error/1" "PID Controller/1"; "PID Controller/1" "DC motor/1"
         "Load/1" "DC motor/2"; "DC motor/1" "Scope/1"; "DC motor/1" "Speed log/1"
         "PID Controller/1" "Voltage log/1"; "DC motor/2" "Current log/1"];
for k = 1:height(pairs)
    add_line(name, pairs(k, 1), pairs(k, 2), "autorouting", "smart");
end
% 戻る線（速さ → 引き算のマイナス）は、下を回るように、通る点を決めて引く
from = get_param(get_param(name + "/DC motor", "PortHandles").Outport(1), "Position");
to   = get_param(get_param(name + "/Error", "PortHandles").Inport(2), "Position");
add_line(name, [from; from(1)+50, from(2); from(1)+50, 250; to(1), 250; to]);
set_param(name, "StopTime", "0.8", "ZeroCrossAlgorithm", "Adaptive", "IgnoredZcDiagnostic", "none")   % set_solver.m の説明を見る
end
