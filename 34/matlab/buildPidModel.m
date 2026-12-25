function file = buildPidModel(name, options)
%BUILDPIDMODEL PID制御とモーターの Simulink モデルを、プログラムで組み立てて保存する
%   file = buildPidModel("pid_motor_model") は、次の形のモデルを results に保存する。
%       目標 → 引き算 → Discrete PID Controller（上限つき）→ モーター → 速さ
%       速さ → Zero-Order Hold（dt ごとに測る）→ 引き算へ戻す
%   数は変数（R・L・K・J・b・Kp・Ki・Kd・Vmax・dt・ref・load_t）で書いてあり、
%   動かすときに compareWithSimulink が渡す。モデルは読み込んだままにする。
%   保存していない変更のある同じ名前のモデルが開いているときは、エラーにする。
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
arguments
    name (1,1) string {mustBeValidVariableName}
    options.Folder (1,1) string {mustBeFolder} = "results"
end

file = fullfile(options.Folder, name + ".slx");
prepareName(name, file)
new_system(name, "Model")

% ---- モーター（サブシステム）：電圧と負荷を入れると、速さが出る ----
motor = name + "/Motor";
add_block("simulink/Ports & Subsystems/Subsystem", motor)
delete_line(motor, "In1/1", "Out1/1")
set_param(motor + "/In1",  "Name", "V")
set_param(motor + "/Out1", "Name", "w")
put(motor, "Sources/In1",               "load")
put(motor, "Math Operations/Sum",       "Voltage sum", "Inputs", "+--", "IconShape", "rectangular")
put(motor, "Math Operations/Gain",      "1 over L",    "Gain", "1/L")
put(motor, "Continuous/Integrator",     "Current")
put(motor, "Math Operations/Gain",      "Torque",      "Gain", "K")
put(motor, "Math Operations/Sum",       "Torque sum",  "Inputs", "+--", "IconShape", "rectangular")
put(motor, "Math Operations/Gain",      "1 over J",    "Gain", "1/J")
put(motor, "Continuous/Integrator",     "Speed")
put(motor, "Math Operations/Gain",      "Resistance",  "Gain", "R", "Orientation", "left")
put(motor, "Math Operations/Gain",      "Back EMF",    "Gain", "K", "Orientation", "left")
put(motor, "Math Operations/Gain",      "Brake",       "Gain", "b", "Orientation", "left")
wire(motor, ["V/1" "Voltage sum/1"; "Voltage sum/1" "1 over L/1"; "1 over L/1" "Current/1"
             "Current/1" "Torque/1"; "Torque/1" "Torque sum/1"; "Torque sum/1" "1 over J/1"
             "1 over J/1" "Speed/1"; "Speed/1" "w/1"
             "Current/1" "Resistance/1"; "Resistance/1" "Voltage sum/2"
             "Speed/1" "Back EMF/1"; "Back EMF/1" "Voltage sum/3"
             "Speed/1" "Brake/1"; "Brake/1" "Torque sum/2"; "load/1" "Torque sum/3"])

% ---- 制御 ----
hold = {"Interpolate", "off", "OutputAfterFinalValue", "Holding final value", "SampleTime", "dt"};
put(name, "Sources/From Workspace",     "Target",    "VariableName", "ref", hold{:})
put(name, "Sources/From Workspace",     "Load",      "VariableName", "load_t", hold{:})
put(name, "Math Operations/Sum",        "Error",     "Inputs", "|+-", "ShowName", "off")
put(name, "Discrete/Discrete PID Controller", "PID", "Controller", "PID", "Form", "Parallel", ...
    "SampleTime", "dt", "P", "Kp", "I", "Ki", "D", "Kd", "IntegratorMethod", "Forward Euler", ...
    "UseFilter", "off", "LimitOutput", "on", "UpperSaturationLimit", "Vmax", "LowerSaturationLimit", "-Vmax", ...
    "AntiWindupMode", "clamping")
put(name, "Discrete/Zero-Order Hold",   "Sensor",    "SampleTime", "dt", "Orientation", "left")
put(name, "Sinks/Scope",                "Scope")
wire(name, ["Target/1" "Error/1"; "Error/1" "PID/1"; "PID/1" "Motor/1"; "Load/1" "Motor/2"
            "Motor/1" "Scope/1"; "Motor/1" "Sensor/1"; "Sensor/1" "Error/2"])

Simulink.BlockDiagram.arrangeSystem(motor)
Simulink.BlockDiagram.arrangeSystem(name)

% ---- 記録するブロックは、戻る線と重ならないように、上に置いてからつなぐ ----
record = {"SaveFormat", "Timeseries", "SampleTime", "dt", "Position"};
scope  = get_param(name + "/Scope", "Position");        % [左 上 右 下]
box    = get_param(motor, "Position");
put(name, "Sinks/To Workspace", "Speed log",   "VariableName", "w_sim", record{:}, [scope(1), scope(2)-75, scope(1)+80, scope(2)-45])
put(name, "Sinks/To Workspace", "Voltage log", "VariableName", "u_sim", record{:}, [box(1), box(2)-75, box(1)+80, box(2)-45])
wire(name, ["Motor/1" "Speed log/1"; "PID/1" "Voltage log/1"])
save_system(name, file, "OverwriteIfChangedOnDisk", true)
end

function put(system, source, block, varargin)
add_block("simulink/" + source, system + "/" + block, varargin{:})
end

function wire(system, pairs)
for k = 1:height(pairs)
    add_line(system, pairs(k, 1), pairs(k, 2), "autorouting", "smart");
end
end

function prepareName(name, file)
% 同じ名前のモデルやファイルとぶつからないかを、作る前に確かめる
if bdIsLoaded(name)
    if get_param(name, "Dirty") == "on"
        error("buildPidModel:unsavedChanges", ...
            "モデル %s に、保存していない変更があります。別の名前で保存するか、close_system(""%s"", 0) で閉じてください。", name, name)
    end
    close_system(name)
end
found = string(which(name));
if strlength(found) > 0 && ~endsWith(found, name + ".slx")
    error("buildPidModel:nameInUse", "%s という名前は、もう使われています（%s）。別の名前にしてください。", name, found)
end
if isfile(file)
    delete(file)
end
end
