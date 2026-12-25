% PI 制御のゲインを、安定余裕・閉ループの極・ステップ応答で確かめる（説明用の例）
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」
% Control System Toolbox が要る。GNU Octave の control パッケージでは確かめたが、MATLAB では確かめていない。
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;   % モーター
s = tf('s');
G = K/((L*s + R)*(J*s + b) + K^2);
H = 1/(0.01*s + 1);               % センサーの遅れ（説明用の例）
% 34本目のゲイン（Kp = 10、Ki = 50）
C = 10 + 50/s;
[Gm, Pm] = margin(C*G)            % センサーの遅れなし
[Gm, Pm] = margin(C*G*H)          % センサーの遅れあり
pole(feedback(C*G, H))            % 実数の部分がプラスの極があれば不安定
% Kp = 1 にして、Ki を 1・2・4 で試す
Kp = 1; Ki = 2;
C = Kp + Ki/s;
figure; bode(C)
[Gm, Pm, Wcg, Wcp] = margin(C*G*H)
pole(feedback(C*G, H))
[y, t] = step(40*feedback(C*G, H), 0:0.0005:2.5);
figure; plot(t, y)
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
overshoot = (max(y)/40 - 1)*100       % 行き過ぎ [%]
settle = t(find(abs(y - 40) > 0.02*40, 1, 'last') + 1)   % ±2% に入ったままになる時刻 [s]
