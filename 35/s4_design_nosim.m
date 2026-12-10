% PI のゲインをモデルから決めて評価する（説明用の例。Simulink を使わない版で、GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s4_design.m と同じ計算。sim('speed_pi') のかわりに、models/speed_pi_rk4.m で同じ式を解く
% s3_validate_nosim.m のあとに動かす
addpath('models')
motor_params_v2                  % モーターは v2 の数
v2 = struct('R', R, 'L', L, 'K', K, 'J', J, 'b', b, 'Tf', Tf);
Km = K/(R*b + K^2)               % 電圧 1 V あたりの落ち着いた速さ（33.037）
taum = J*R/(R*b + K^2)           % 時定数（0.044222 秒）
% ---- 制御なし：2000 rpm になる電圧をかけ続けて、0.4 秒で負荷 0.01 N·m ----
V0 = R*(b*209.44 + Tf)/K + K*209.44               % 摩擦の分も入れた電圧（6.4 V）
[to, wo] = motor_rk4(v2, [0; 0.1; 0.8], [0; V0; V0], 0.8, false, [0.4 0.01]);
figure; plot(to, wo)
min(wo(to >= 0.4))               % 187.4（10.5% 下がる）
% ---- step_metrics の答え合わせ（時定数 0.02 秒の1次遅れ。立ち上がりは約 2.2 倍） ----
t = (0:1e-4:0.8)';
w = 209.44*(1 - exp(-(t - 0.1)/0.02)).*(t >= 0.1);
m = step_metrics(t, w, 209.44, 0.1, 0.45);
m.rise                           % 0.0439
% ---- λ = 0.02 と 0.01、アンチワインドアップ clamping と なし ----
lam = [0.02 0.01];
P = taum./(Km*lam)               % 0.066928  0.1339
I = 1./(Km*lam)                  % 1.5135  3.0269
[t, wc, uc] = speed_pi_rk4(v2, P, I, 'clamping');  % 列ごとに1つの λ
[~, wn, un] = speed_pi_rk4(v2, P, I, 'none');
figure; plot(t, [wc wn]); legend('0.02 clamping', '0.01 clamping', '0.02 なし', '0.01 なし')
figure; plot(t, [uc un])
fprintf('  λ     対策       立ち上がり  行き過ぎ  整定    落ち込み  戻るまで\n');
for k = 1:2
    mc = step_metrics(t, wc(:, k), 209.44, 0.1, 0.4);
    mn = step_metrics(t, wn(:, k), 209.44, 0.1, 0.4);
    fprintf('%6.3f  clamping   %6.4f    %5.2f%%   %6.4f  %5.2f%%   %6.4f\n', lam(k), mc.rise, mc.os, mc.ts, mc.drop, mc.rec);
    fprintf('%6.3f  なし       %6.4f    %5.2f%%   %6.4f  %5.2f%%   %6.4f\n', lam(k), mn.rise, mn.os, mn.ts, mn.drop, mn.rec);
end
max(wn(:, 2))                    % λ = 0.01・対策なしの最大（224.8 rad/s、約 2146 rpm）
uc(end, 2)                       % 負荷をかけたあとの電圧（7.1 V）
% ---- 選んだ設計：λ = 0.01、clamping ----
lam = 0.01;
P = taum/(Km*lam);
I = 1/(Km*lam);
m = step_metrics(t, wc(:, 2), 209.44, 0.1, 0.4)    % 5つとも合格
