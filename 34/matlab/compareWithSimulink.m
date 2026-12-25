function T = compareWithSimulink(name, motor, gains, dt, Vmax)
%COMPAREWITHSIMULINK 同じ条件を simulatePid と Simulink で動かして、答えの差を表にする
%   Simulink の計算のしかたを ode1（固定ステップ dt）にすると、動画と同じオイラー法になり、
%   ode45 で細かく解くと、MotorStep="exact" と同じ考え方になる。
%   どちらも差が小さければ、コードとモデルの両方が、同じ式・同じ制御を表している。
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
arguments
    name (1,1) string
    motor (1,1) struct
    gains (1,1) struct
    dt (1,1) double {mustBePositive}
    Vmax (1,1) double {mustBePositive, mustBeFinite}
end

% 名前・目標・負荷・終了時間・ソルバー・コードの側のモーターの進め方
cases = {"動画と同じ（オイラー法）", [0 40],             [0 0],        2, "ode1",  "euler"
         "細かく解く",               [0 40],             [0 0],        2, "ode45", "exact"
         "目標 40→60→20",            [0 40; 1 60; 2 20], [0 0],        3, "ode45", "exact"
         "2 秒で負荷 0.2 N·m",       [0 40],             [0 0; 2 0.2], 4, "ode45", "exact"};
n = height(cases);
[speedGap, voltageGap, wMax] = deal(zeros(n, 1));
for k = 1:n
    [~, ref, load_t, stopTime, solver, motorStep] = cases{k, :};
    code = simulatePid(motor, gains, Reference=ref, Load=load_t, StopTime=stopTime, ...
        SampleTime=dt, VoltageLimit=Vmax, AntiWindup="clamping", MotorStep=motorStep);

    in = Simulink.SimulationInput(name);
    values = {"R", motor.R, "L", motor.L, "K", motor.K, "J", motor.J, "b", motor.b, "dt", dt, "Vmax", Vmax, ...
              "Kp", gains.Kp, "Ki", gains.Ki, "Kd", gains.Kd, "ref", ref, "load_t", load_t};
    for j = 1:2:numel(values)
        in = setVariable(in, values{j}, values{j+1});
    end
    in = setModelParameter(in, "StopTime", sprintf("%.15g", stopTime));
    if solver == "ode1"
        in = setModelParameter(in, "SolverType", "Fixed-step", "Solver", "ode1", "FixedStep", sprintf("%.15g", dt));
    else
        in = setModelParameter(in, "SolverType", "Variable-step", "Solver", solver, "RelTol", "1e-8", "AbsTol", "1e-9");
    end
    out = sim(in);

    speedGap(k)   = max(abs(squeeze(out.w_sim.Data) - code.w));
    voltageGap(k) = max(abs(squeeze(out.u_sim.Data) - code.V));
    wMax(k)       = max(code.w);
end
T = table(string(cases(:, 1)), string(cases(:, 5)), wMax, speedGap, voltageGap, ...
    VariableNames=["case" "solver" "wMax_rad_s" "maxSpeedGap_rad_s" "maxVoltageGap_V"]);
end
