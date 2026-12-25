function [best, summary, converged] = tunePid(motor, start, options)
%TUNEPID 目的の式がいちばん小さくなる PID のゲインを探す
%   [best, summary] = tunePid(motor, start) は、start のゲインとその 1/10 から始めて探す。
%   summary は、初めのゲインと選んだゲインの点数の内わけ。
%   converged は、探し終わったかどうか（回数の上限で止まったら false）。
%
%   目的の式は、次の3つを「このくらいなら 1 点」の大きさで割って足したもの。
%     追いつき    目標を変えたあとと、負荷をかけたあとの、時間の重みつきのずれ
%     行き過ぎ    目標を超えた分
%     電圧の動き  1回の制御で電圧が動く量の平均
%   3つ目を入れないと、測ったばらつきで電圧がはげしくゆれる、大きすぎるゲインが選ばれる。
%   モーターの重さを InertiaScale 倍にした場合も計算して、平均の点数で選ぶ。
%   重みを変えると答えも変わる。どの重みで選んだかを、必ず記録しておく。
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
arguments
    motor (1,1) struct
    start (1,1) struct
    options.Target (1,1) double {mustBePositive} = 40
    options.VoltageLimit (1,1) double {mustBePositive} = 24
    options.SampleTime (1,1) double {mustBePositive} = 1e-3
    options.Load (1,1) double = 0.2
    options.Noise (1,1) double {mustBeNonnegative} = 0.2
    options.InertiaScale (1,:) double {mustBePositive} = [0.7 1 1.5]
    options.Weights (1,3) double {mustBeNonnegative} = [1 1 1]   % 追いつき・行き過ぎ・電圧の動き
    options.MaxEvaluations (1,1) double {mustBeInteger, mustBePositive} = 300
end

saved = rng;                                  % 毎回同じばらつきでくらべるため、乱数の状態を戻しながら使う
restore = onCleanup(@() rng(saved));
asGains = @(q) struct("Kp", 10^q(1), "Ki", 10^q(2), "Kd", 10^q(3)*(q(3) > -3));   % けたで探す。Kd は 0.001 以下なら 0
cost = @(q) score(asGains(q), motor, options, saved);
setup = optimset(TolX=1e-2, TolFun=1e-3, MaxFunEvals=options.MaxEvaluations, Display="off");

q0 = log10(max([start.Kp start.Ki start.Kd], 1e-4));
bestCost = Inf;
for shift = [0 -1]                            % 初めの値を2通り（たまたまの答えを避ける）
    [q, value, flag] = fminsearch(cost, q0 + shift, setup);
    if value < bestCost
        bestCost = value;
        best = asGains(q);
        converged = flag == 1;
    end
end

[totals, parts] = deal(zeros(2, 1), zeros(2, 3));
[totals(1), parts(1, :)] = score(start, motor, options, saved);
[totals(2), parts(2, :)] = score(best,  motor, options, saved);
summary = table(["初め"; "選んだ"], [start.Kp; best.Kp], [start.Ki; best.Ki], [start.Kd; best.Kd], ...
    parts(:, 1), parts(:, 2), parts(:, 3), totals, ...
    VariableNames=["gains" "Kp" "Ki" "Kd" "tracking" "overshoot" "voltageMotion" "total"]);
end

function [total, parts] = score(gains, motor, o, seed)
% 1点の大きさ：ずれ 0.01 s²（負荷のあとは 0.0005 s²）、行き過ぎ 2%、電圧の動き 上限の 2%
loadTime = 0.8;
parts = zeros(1, 3);
for scale = o.InertiaScale
    m = motor;
    m.J = motor.J*scale;
    rng(seed)
    d = simulatePid(m, gains, Reference=o.Target, Load=[0 0; loadTime o.Load], StopTime=2*loadTime, ...
        SampleTime=o.SampleTime, VoltageLimit=o.VoltageLimit, Noise=o.Noise, DerivativeFilter=5e-3);
    gap    = abs(d.r - d.w)/o.Target;
    before = d.t < loadTime;
    after  = ~before;
    track  = sum(d.t(before).*gap(before))*o.SampleTime/0.01 ...
           + sum((d.t(after) - loadTime).*gap(after))*o.SampleTime/0.0005;
    over   = max(0, max(d.w)/o.Target - 1)/0.02;
    motion = mean(abs(diff(d.V)))/o.VoltageLimit/0.02;
    parts  = parts + [track over motion].*o.Weights/numel(o.InertiaScale);
end
total = sum(parts);
end
