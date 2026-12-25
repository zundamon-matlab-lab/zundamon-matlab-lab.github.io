% P 制御のフィードバックを作り、安定余裕（ゲイン余裕・位相余裕）を調べる（説明用の例）
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」
% Control System Toolbox が要る。GNU Octave の control パッケージでは確かめたが、MATLAB では確かめていない。
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;   % モーター
s = tf('s');
G = K/((L*s + R)*(J*s + b) + K^2);
Kp = 1;                           % 3 や 10 にも変えて試す
T = feedback(Kp*G, 1)             % 閉ループ（何も指定しなければマイナスで戻す）
40*dcgain(T)                      % 目標 40 rad/s のときの最後の速さ
figure; step(40*T)
% 帯域幅（ゆっくりの所の値から −3 dB 下がる角周波数）。MATLAB なら bandwidth(T) の1行
w = logspace(-1, 3, 20001);
h = abs(squeeze(freqresp(T, w)));
wb = w(find(h < abs(dcgain(T))*10^(-3/20), 1))
% 一巡伝達関数 Kp*G の安定余裕
[Gm, Pm, Wcg, Wcp] = margin(Kp*G)
% センサーの応答の遅れ（説明用の1次遅れ）を、戻る道に入れる
H = 1/(0.01*s + 1);
[Gm, Pm, Wcg, Wcp] = margin(Kp*G*H)
figure; margin(Kp*G*H)
% Kp をゲイン余裕と同じ倍にすると、揺れが続く境目になる
figure; step(40*feedback((Kp*Gm)*G, H), 0:0.001:2)
