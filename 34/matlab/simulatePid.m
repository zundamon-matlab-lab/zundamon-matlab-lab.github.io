function data = simulatePid(motor, gains, options)
%SIMULATEPID 電圧の上限つきの PID制御で、DCモーターを回す
%   data = simulatePid(motor, gains, Reference=40) は、時刻ごとの表
%   （t [s]・r 目標・w 速さ [rad/s]・V 電圧 [V]・i 電流 [A]・load 負荷 [N·m]）を返す。
%     motor は R・L・K・J・b、gains は Kp・Ki・Kd を入れた構造体。
%
%   名前つきの設定（省くと、かっこの中の値）
%     Reference, Load   目標（40）と負荷（0）。[時刻 値; 時刻 値; …] で途中から変えられる
%     StopTime (2), SampleTime (1e-3)   終了時間と、制御の間隔 [s]
%     VoltageLimit (24)   電圧の上限 [V]。Inf で上限なし
%     AntiWindup ("clamping")   積分のためすぎの対策
%        "none"         何もしない
%        "conditional"  電圧を切った回は、積分を足さない（動画の方法）
%        "clamping"     切っていて、さらに外へ向かう分だけ足さない（Simulink の clamping と同じ考え方）
%     DerivativeOn ("error")   "measurement" にすると、目標を変えた瞬間に D がはねない
%     DerivativeFilter (0)     微分をなめらかにする時定数 [s]
%     Noise (0)                速さを測るときのばらつき（標準偏差）[rad/s]。乱数は rng で決める
%     MotorStep ("exact")      間隔の間のモーターの動き。"euler" は動画と同じ、粗い進め方
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
arguments
    motor (1,1) struct {mustHaveFields(motor, ["R" "L" "K" "J" "b"])}
    gains (1,1) struct {mustHaveFields(gains, ["Kp" "Ki" "Kd"])}
    options.Reference double {mustBeScalarOrSteps} = 40
    options.Load double {mustBeScalarOrSteps} = 0
    options.StopTime (1,1) double {mustBePositive, mustBeFinite} = 2
    options.SampleTime (1,1) double {mustBePositive, mustBeFinite} = 1e-3
    options.VoltageLimit (1,1) double {mustBePositive} = 24
    options.AntiWindup (1,1) string {mustBeMember(options.AntiWindup, ["none" "conditional" "clamping"])} = "clamping"
    options.DerivativeOn (1,1) string {mustBeMember(options.DerivativeOn, ["error" "measurement"])} = "error"
    options.DerivativeFilter (1,1) double {mustBeNonnegative} = 0
    options.Noise (1,1) double {mustBeNonnegative} = 0
    options.MotorStep (1,1) string {mustBeMember(options.MotorStep, ["exact" "euler"])} = "exact"
end

dt = options.SampleTime;
n  = round(options.StopTime/dt);
t  = (0:n)'*dt;
r  = stepSignal(options.Reference, t);
TL = stepSignal(options.Load, t);
noise = options.Noise*randn(n+1, 1);

% モーター：x = [電流; 速さ]、次の x = Ad*x + Bd*[電圧; 負荷]
A = [-motor.R/motor.L, -motor.K/motor.L; motor.K/motor.J, -motor.b/motor.J];
B = [1/motor.L, 0; 0, -1/motor.J];
if options.MotorStep == "euler"
    Ad = eye(2) + A*dt;
    Bd = B*dt;
else                                   % 間隔の間、電圧と負荷が一定なら、式どおりに進められる
    M  = expm([A, B; zeros(2, 4)]*dt);
    Ad = M(1:2, 1:2);
    Bd = M(1:2, 3:4);
end

Kp = gains.Kp;  Ki = gains.Ki;  Kd = gains.Kd;
Vmax = options.VoltageLimit;
stopAlways  = options.AntiWindup == "conditional";
stopOutward = options.AntiWindup == "clamping";
onError     = options.DerivativeOn == "error";
tf          = options.DerivativeFilter;

[V, i, w] = deal(zeros(n+1, 1));
x    = [0; 0];
esum = 0;                              % ずれの積み重ね
D    = 0;                              % 微分の項
previous = [];                         % 前の回の値（最初の回は、差を 0 にする）
for k = 1:n+1
    i(k) = x(1);
    w(k) = x(2);
    y = w(k) + noise(k);               % 測った速さ
    e = r(k) - y;
    if onError, source = e; else, source = -y; end
    if isempty(previous), previous = source; end
    D = (tf*D + Kd*(source - previous))/(tf + dt);
    previous = source;

    wanted = Kp*e + Ki*esum + D;       % ほしい電圧
    V(k) = min(max(wanted, -Vmax), Vmax);
    cut = wanted ~= V(k);
    if ~(cut && (stopAlways || (stopOutward && (wanted - V(k))*Ki*e > 0)))
        esum = esum + e*dt;
    end
    x = Ad*x + Bd*[V(k); TL(k)];
end
data = table(t, r, w, V, i, TL, VariableNames=["t" "r" "w" "V" "i" "load"]);
data.Properties.VariableUnits = ["s" "rad/s" "rad/s" "V" "A" "N*m"];
end

function y = stepSignal(steps, t)
% 数1つなら一定、[時刻 値; …] なら、その時刻から値を変える
if isscalar(steps)
    y = repmat(steps, size(t));
    return
end
y = zeros(size(t));
for k = 1:height(steps)
    y(t >= steps(k, 1) - 1e-9) = steps(k, 2);
end
end

function mustHaveFields(s, names)
lost = setdiff(names, string(fieldnames(s)));
if ~isempty(lost)
    error("simulatePid:missingField", "構造体に %s がありません。", join(lost, "・"))
end
end

function mustBeScalarOrSteps(v)
if isscalar(v) && isfinite(v), return, end
if size(v, 2) ~= 2 || any(~isfinite(v), "all") || any(diff(v(:, 1)) <= 0)
    error("simulatePid:badSteps", "数1つか、[時刻 値; 時刻 値; …]（時刻は増えていく順）で書いてください。")
end
end
