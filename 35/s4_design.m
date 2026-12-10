% PI のゲインをモデルから決めて、Simulink のモデル speed_pi で動かして評価する（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% Simulink のモデル speed_pi.slx が要る（models/ に保存しておく）。s3_validate.m のあとに動かす
motor_params_v2                  % モーターは v2 の数
Km = K/(R*b + K^2)               % 電圧 1 V あたりの落ち着いた速さ（33.037）
taum = J*R/(R*b + K^2)           % 時定数（0.044222 秒）
% ---- step_metrics の答え合わせ（時定数 0.02 秒の1次遅れ。立ち上がりは約 2.2 倍） ----
t = (0:1e-4:0.8)';
w = 209.44*(1 - exp(-(t - 0.1)/0.02)).*(t >= 0.1);
m = step_metrics(t, w, 209.44, 0.1, 0.45);
m.rise                           % 0.0439
% ---- λ = 0.02 秒 ----
lam = 0.02;
P = taum/(Km*lam)                % 0.066928
I = 1/(Km*lam)                   % 1.5135
out = sim('speed_pi');
w = out.w_sim;
m = step_metrics(w.Time, w.Data, 209.44, 0.1, 0.4)   % 立ち上がり 0.051 秒で不合格
% ---- λ = 0.01 秒（選んだ設計） ----
lam = 0.01;
P = taum/(Km*lam)                % 0.1339
I = 1/(Km*lam)                   % 3.0269
out = sim('speed_pi');
w = out.w_sim;
m = step_metrics(w.Time, w.Data, 209.44, 0.1, 0.4)   % 5つとも合格
% アンチワインドアップを「なし」にした結果は、PID Controller の画面で
% 「アンチワインドアップ手法」を切りかえて、もう一度動かして調べる
