function result = runMotorModel(name, p, stopTime, options)
%RUNMOTORMODEL 組み立てたモデルに数を渡して動かし、時刻と速さの表を返す
%   result = runMotorModel("motor_brake", p, 10) は、表 result（変数 t・w）を返す。
%     p は motorParameters で作る。モデルのファイルもワークスペースの変数も書きかえない。
%   Solver="ode1", FixedStep=0.01 のように、計算のしかた（ソルバー）と刻みを選べる。
%     省くと Simulink が自動で選ぶ。選ばれた名前は result.Properties.Description に入る。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    name (1,1) string
    p (1,1) struct
    stopTime (1,1) double {mustBePositive, mustBeFinite}
    options.Solver (1,1) string = "auto"
    options.FixedStep (1,1) double {mustBeNonnegative} = 0
end

in = Simulink.SimulationInput(name);
for field = ["T" "J" "b" "w0"]
    in = setVariable(in, field, p.(field));
end
in = setModelParameter(in, "StopTime", sprintf("%.15g", stopTime));
if options.FixedStep > 0
    in = setModelParameter(in, "SolverType", "Fixed-step", "Solver", options.Solver, ...
        "FixedStep", sprintf("%.15g", options.FixedStep));
elseif options.Solver ~= "auto"
    in = setModelParameter(in, "SolverType", "Variable-step", "Solver", options.Solver);
end
out = sim(in);

result = table(out.w_sim.Time, squeeze(out.w_sim.Data), VariableNames=["t" "w"]);
result.Properties.VariableUnits = ["s" "rad/s"];
result.Properties.Description = string(out.SimulationMetadata.ModelInfo.SolverInfo.Solver);
end
