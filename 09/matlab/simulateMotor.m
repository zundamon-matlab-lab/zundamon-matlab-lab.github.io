function run = simulateMotor(motor, voltage, stopTime, options)
%SIMULATEMOTOR 電圧をかけたモーターを、止まっている所から解く
%   run = simulateMotor(motor, 10, 3) は、10 V を 3 秒間かけたときの結果を返す。
%   電圧は、時刻の関数 @(t) 10*sin(2*pi*t) でもよい（なめらかに変わるもの）。
%     run.data       表 t [s]・V [V]・i [A]・w [rad/s]
%     run.peak       電流のいちばん大きい所（t・i。増え方が 0 になる時刻を求める。なければ NaN）
%     run.reachTime  WatchSpeed の速さに初めて届いた時刻（届かなければ NaN）
%     run.energy     エネルギーの出入り [J]（error は、合わない分）
%     run.steps      ソルバーが進めた歩数
%   名前つきの設定：RelTol（許容値、既定 1e-6）、InitialState（[電流; 速さ]）、
%     WatchSpeed（調べたい速さ）、StopAtSpeed=true（その速さに届いたら計算を止める）、
%     Solver（"ode45" か、L がとても小さいとき向けの "ode15s"）
%
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」（説明用の例）
arguments
    motor (1,1) struct
    voltage (1,1) {mustBeA(voltage, ["double" "function_handle"])}
    stopTime (1,1) double {mustBeFinite, mustBePositive}
    options.RelTol (1,1) double {mustBeGreaterThanOrEqual(options.RelTol, 1e-12), mustBeLessThan(options.RelTol, 0.1)} = 1e-6
    options.InitialState (2,1) double {mustBeFinite} = [0; 0]
    options.WatchSpeed (1,1) double = NaN
    options.StopAtSpeed (1,1) logical = false
    options.Solver (1,1) string {mustBeMember(options.Solver, ["ode45" "ode15s"])} = "ode45"
end

if isa(voltage, "double")
    volt = @(t) voltage;
else
    volt = voltage;
end

% 電流と速さのほかに、エネルギーの出入り（電源・抵抗・ブレーキ）も一緒に積み上げる
odefun = @(t, x) [motor.rhs(volt(t), x(1:2))
                  volt(t)*x(1)
                  motor.R*x(1)^2
                  motor.b*x(2)^2];
settings = odeset(RelTol=options.RelTol, AbsTol=options.RelTol*1e-2, ...
    Events=@(t, x) watch(t, x, motor, volt, options));
solve = str2func(options.Solver);
sol = solve(odefun, [0 stopTime], [options.InitialState; 0; 0; 0], settings);

% 1歩を4つに分けた時刻の値も出す（線がなめらかになる。[t, x] = ode45(...) の既定と同じ考え方）
run.steps = numel(sol.x) - 1;
t = interp1(0:run.steps, sol.x, 0:0.25:run.steps).';
x = deval(sol, t).';
i = x(:, 1);
w = x(:, 2);
run.data = table(t, arrayfun(volt, t), i, w, VariableNames=["t" "V" "i" "w"]);
run.data.Properties.VariableUnits = ["s" "V" "A" "rad/s"];

% イベント：1 = 電流のてっぺん、2 = 決めた速さに届いた
run.peak = struct("t", NaN, "i", NaN);
run.reachTime = NaN;
if ~isempty(sol.xe)
    top = find(sol.ie == 1);
    if ~isempty(top)
        [run.peak.i, best] = max(sol.ye(1, top));
        run.peak.t = sol.xe(top(best));
    end
    reached = find(sol.ie == 2, 1);
    if ~isempty(reached)
        run.reachTime = sol.xe(reached);
    end
end

% エネルギー：入った分 = 熱になった分 + 今たまっている分 − 最初にたまっていた分
stored = @(x) [motor.L*x(1)^2, motor.J*x(2)^2]/2;
change = stored([i(end) w(end)]) - stored(options.InitialState);
e.input    = sol.y(3, end);
e.resistor = sol.y(4, end);
e.brake    = sol.y(5, end);
e.magnetic = change(1);
e.kinetic  = change(2);
e.error    = e.input - e.resistor - e.brake - e.magnetic - e.kinetic;
run.energy = e;
end

function [value, isTerminal, direction] = watch(t, x, motor, volt, options)
rate = motor.rhs(volt(t), x(1:2));
gap  = x(2) - options.WatchSpeed;
if isnan(gap)
    gap = -1;                                   % 調べない（符号が変わらない）
end
value      = [rate(1); gap];
isTerminal = [false; options.StopAtSpeed];
direction  = [-1; 1];                           % 電流：増える→減る、速さ：下から上へ
end
