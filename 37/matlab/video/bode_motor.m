% DCモーターの伝達関数と、PI 制御の安定余裕を調べる（説明用の例）
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」
% Control System Toolbox が要る。GNU Octave の control パッケージでは確かめたが、MATLAB では確かめていない。
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;   % モーター
s = tf('s');
G = K/((L*s + R)*(J*s + b) + K^2);  % 電圧 → 回転の速さ
H = 1/(0.01*s + 1);                 % センサーの遅れ（説明用の例）
Kp = 1; Ki = 2;                     % PI 制御のゲイン
C = Kp + Ki/s;
figure; bode(G)
figure; margin(C*G*H)
[Gm, Pm] = margin(C*G*H)            % ゲイン余裕（倍率）と位相余裕（度）
T = feedback(C*G, H);               % 閉ループ（H は戻る道）
figure; step(40*T)                  % 目標 40 rad/s
