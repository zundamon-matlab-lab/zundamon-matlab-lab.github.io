% PID制御でモーターを回す：目標を 40 → 60 → 20 に変える（説明用の例）
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」
R = 1; L = 0.05; K = 0.1;    % モーター（9本目と同じ）
J = 0.01; b = 0.01;
r = 40;                      % 目標 [rad/s]（約382 rpm）
Kp = 10; Ki = 50; Kd = 0.2;  % ゲイン
Vmax = 24;                   % 電圧の上限 [V]
dt = 0.001;                  % 1 ms ごと
t = 0:dt:3;
w = zeros(size(t));          % 速さ [rad/s]
V = zeros(size(t));          % 電圧 [V]
cur = 0;                     % 電流 [A]
esum = 0;                    % ずれの積み重ね
eprev = r - w(1);            % 前のずれ
for k = 1:numel(t)-1
    % 制御：速さから電圧を決める
    if t(k) >= 1, r = 60; end   % 1秒で目標を60に
    if t(k) >= 2, r = 20; end   % 2秒で目標を20に
    e = r - w(k);
    de = (e - eprev) / dt;
    Vpid = Kp*e + Ki*esum + Kd*de;
    V(k) = min(max(Vpid, -Vmax), Vmax);
    if V(k) == Vpid          % 上限で切っていないとき
        esum = esum + e*dt;
    end
    eprev = e;
    % モーター（オイラー法）
    dcur = (V(k) - R*cur - K*w(k)) / L;
    dw = (K*cur - b*w(k)) / J;
    cur = cur + dcur*dt;
    w(k+1) = w(k) + dw*dt;
end
figure; plot(t, w)
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
figure; plot(t(1:end-1), V(1:end-1))
xlabel('時間 [s]'); ylabel('電圧 [V]')
rpm = w * 60 / (2*pi);       % rpm で見るとき
