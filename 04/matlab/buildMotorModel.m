function file = buildMotorModel(name, options)
%BUILDMOTORMODEL モーターの Simulink モデルを、プログラムで組み立てて保存する
%   file = buildMotorModel("motor_brake") は、動画と同じブロック線図
%       トルク T → 引き算 → ×(1/J) → 積分 → 速さ（Scope と To Workspace）
%       速さ → ×b → 引き算へ戻す（ブレーキ）
%   を作り、results/motor_brake.slx に保存する。モデルは開いた（読み込んだ）ままにする。
%   Brake=false にすると、ブレーキのない形（動画の前半）になる。
%
%   ブロックの数は T・J・b・w0 という変数で書いてあるので、動かすときに値を渡す（runMotorModel）。
%   同じ場所の古いファイルは上書きする。次のときは、何もしないでエラーにする。
%     保存していない変更のある同じ名前のモデルが開いている／その名前を別のファイルが使っている
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    name (1,1) string {mustBeValidVariableName}
    options.Folder (1,1) string {mustBeFolder} = "results"
    options.Brake  (1,1) logical = true
end

file = fullfile(options.Folder, name + ".slx");
prepareName(name, file)
new_system(name, "Model")

% ---- ブロックを置く（ライブラリの場所は英語の名前で書く） ----
add = @(source, block, varargin) add_block("simulink/" + source, name + "/" + block, varargin{:});
add("Sources/Constant",          "Torque",          "Value", "T")
add("Math Operations/Gain",      "Inverse inertia", "Gain", "1/J")
add("Continuous/Integrator",     "Integrator",      "InitialCondition", "w0")
add("Sinks/Scope",               "Scope")
if options.Brake
    add("Math Operations/Sum",   "Sum",             "Inputs", "|+-")          % ＋がトルク、−がブレーキ
    add("Math Operations/Gain",  "Brake",           "Gain", "b", "Orientation", "left")
end

% ---- 線を引く（"ブロック/入口か出口の番号"） ----
connect = @(from, to) add_line(name, from, to, "autorouting", "smart");
if options.Brake
    connect("Torque/1", "Sum/1")
    connect("Sum/1", "Inverse inertia/1")
    connect("Integrator/1", "Brake/1")
    connect("Brake/1", "Sum/2")
else
    connect("Torque/1", "Inverse inertia/1")
end
connect("Inverse inertia/1", "Integrator/1")
connect("Integrator/1", "Scope/1")

Simulink.BlockDiagram.arrangeSystem(name)      % 見やすい位置に並べ直す

% 結果を MATLAB へ渡すブロックは、戻る線と重ならないように、Scope の上に置いてからつなぐ
scope = get_param(name + "/Scope", "Position");              % [左 上 右 下]
add("Sinks/To Workspace",        "To Workspace",    "VariableName", "w_sim", "SaveFormat", "Timeseries", ...
    "Position", scope + [0 -75 40 -75])
connect("Integrator/1", "To Workspace/1")
set_param(name, "StopTime", "10")
save_system(name, file, "OverwriteIfChangedOnDisk", true)
end

function prepareName(name, file)
% 同じ名前のモデルやファイルとぶつからないかを、作る前に確かめる
if bdIsLoaded(name)
    if get_param(name, "Dirty") == "on"
        error("buildMotorModel:unsavedChanges", ...
            "モデル %s に、保存していない変更があります。別の名前で保存するか、close_system(""%s"", 0) で閉じてください。", ...
            name, name)
    end
    close_system(name)
end
found = string(which(name));
if strlength(found) > 0 && ~endsWith(found, name + ".slx")
    error("buildMotorModel:nameInUse", "%s という名前は、もう使われています（%s）。別の名前にしてください。", name, found)
end
if isfile(file)
    delete(file)
end
end
