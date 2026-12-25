% DCモーターの伝達関数を作り、ステップ応答・極・sin の入力・ボード線図を見る（説明用の例）
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」
% Control System Toolbox が要る。GNU Octave の control パッケージでは確かめたが、MATLAB では確かめていない。
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;   % モーター（34本目と同じ）
s = tf('s');
G1 = 5/(0.5*s + 1)                % L を省いた1次遅れ（tf(5, [0.5 1]) でも同じ）
G = K/((L*s + R)*(J*s + b) + K^2) % L も入れたモーター（電圧 → 回転の速さ）
dcgain(G1)                        % ずっと同じ電圧を入れたときの倍率
pole(G)                           % 極（分母を 0 にする s）
figure; step(8*G, 8*G1)           % 8 V を急に入れる
% 1 V・2 rad/s の sin の電圧を入れる
t = (0:0.001:10)';
figure; lsim(G1, sin(2*t), t)
% ボード線図
figure; bode(G, G1)
[mag, phase] = bode(G1, [0.5 2 20]);
[squeeze(mag) squeeze(phase)]     % 倍率と度（0.5・2・20 rad/s）
