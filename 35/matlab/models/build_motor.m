function build_motor(name, coulomb)
%BUILD_MOTOR 測った電圧を入れて、モーターの速さを出すモデルを組み立てる（motor_v1・motor_v2）
%   From Workspace（変数 Vin）→ DC motor → To Workspace（変数 w_sim）と Scope
%   coulomb が true なら、クーロン摩擦も入れる（motor_v2）。保存は prepare_models がする。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    name (1,1) string {mustBeValidVariableName}
    coulomb (1,1) logical
end

new_system(name, "Model")
add_motor(name, coulomb, false)
add_block("simulink/Sources/From Workspace", name + "/Voltage", "VariableName", "Vin", ...
    "Interpolate", "off", "OutputAfterFinalValue", "Holding final value")   % 次の点まで前の値を保つ
add_block("simulink/Sinks/Scope", name + "/Scope")
record = {"SaveFormat", "Timeseries", "VariableName"};                 % 結果を MATLAB へ渡すブロック（out.w_sim など）
add_block("simulink/Sinks/To Workspace", name + "/Speed log",   record{:}, "w_sim")
add_block("simulink/Sinks/To Workspace", name + "/Current log", record{:}, "i_sim")
add_line(name, "Voltage/1", "DC motor/1", "autorouting", "smart");
add_line(name, "DC motor/1", "Speed log/1", "autorouting", "smart");
add_line(name, "DC motor/1", "Scope/1", "autorouting", "smart");
add_line(name, "DC motor/2", "Current log/1", "autorouting", "smart");
Simulink.BlockDiagram.arrangeSystem(name)
set_param(name, "StopTime", "0.6", "ZeroCrossAlgorithm", "Adaptive", "IgnoredZcDiagnostic", "none")   % set_solver.m の説明を見る
end
