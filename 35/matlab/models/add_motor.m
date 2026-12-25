function add_motor(model, coulomb, load)
%ADD_MOTOR モデル model の中に、「DC motor」のサブシステムを組み立てる
%   電流の式：L di/dt = V − R i − K w      回転の式：J dw/dt = K i − 摩擦 − 負荷
%   coulomb が true なら、摩擦に Coulomb and Viscous Friction ブロック（b と Tf）を使う。
%   false なら Gain（b）だけ。load が true なら、2つ目の入力に負荷のトルクを足す。
%   数は R・L・K・J・b・Tf という変数で書く（値は、動かすときに渡す）。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    model (1,1) string
    coulomb (1,1) logical
    load (1,1) logical
end

motor = model + "/DC motor";
add_block("simulink/Ports & Subsystems/Subsystem", motor)
delete_line(motor, "In1/1", "Out1/1")
set_param(motor + "/In1",  "Name", "V")
set_param(motor + "/Out1", "Name", "w")
put = @(source, name, varargin) add_block("simulink/" + source, motor + "/" + name, varargin{:});
wire = @(from, to) add_line(motor, from, to, "autorouting", "smart");

% ---- 電流の式 ----
put("Math Operations/Sum",   "Voltage sum", "Inputs", "+--", "IconShape", "rectangular")
put("Math Operations/Gain",  "1 over L",    "Gain", "1/L")
put("Continuous/Integrator", "Current",     "InitialCondition", "0")
put("Math Operations/Gain",  "Resistance",  "Gain", "R", "Orientation", "left")
% ---- 回転の式 ----
signs = ["+-" "+--"];
put("Math Operations/Gain",  "Torque",      "Gain", "K")
put("Math Operations/Sum",   "Torque sum",  "Inputs", signs(1 + load), "IconShape", "rectangular")
put("Math Operations/Gain",  "1 over J",    "Gain", "1/J")
put("Continuous/Integrator", "Speed",       "InitialCondition", "0")
put("Math Operations/Gain",  "Back EMF",    "Gain", "K", "Orientation", "left")
if coulomb
    put("Discontinuities/Coulomb & Viscous Friction", "Friction", "gain", "b", "offset", "Tf", "Orientation", "left")
else
    put("Math Operations/Gain", "Friction", "Gain", "b", "Orientation", "left")
end
put("Sinks/Out1", "i")

wire("V/1", "Voltage sum/1")
wire("Voltage sum/1", "1 over L/1")
wire("1 over L/1", "Current/1")
wire("Current/1", "Torque/1")
wire("Torque/1", "Torque sum/1")
wire("Torque sum/1", "1 over J/1")
wire("1 over J/1", "Speed/1")
wire("Speed/1", "w/1")
wire("Current/1", "i/1")
wire("Current/1", "Resistance/1")
wire("Resistance/1", "Voltage sum/2")
wire("Speed/1", "Back EMF/1")
wire("Back EMF/1", "Voltage sum/3")
wire("Speed/1", "Friction/1")
wire("Friction/1", "Torque sum/2")
if load
    put("Sources/In1", "load")
    wire("load/1", "Torque sum/3")
end
Simulink.BlockDiagram.arrangeSystem(motor)
end
