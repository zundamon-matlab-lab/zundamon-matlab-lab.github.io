%% s4：PI のゲインをモデルから決めて、要求仕様で評価する（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s3_validate.m のあとに動かす。Simulink のモデル speed_pi を使う
fprintf("\n---- s4 設計 ----\n")
Km   = K/(R*b + K^2);                     % 電圧 1 V あたりの落ち着いた速さ
taum = J2*R/(R*b + K^2);                  % モーターの時定数 [s]
gainP = @(lam) taum./(Km*lam);            % λ から P と I を決める
gainI = @(lam) 1./(Km*lam);
fprintf("Km = %.3f、taum = %.6f 秒\n", Km, taum)

% ---- 制御なし：2000 rpm になる電圧をかけ続けて、途中で負荷をかける（この計算だけ RK4 の関数で） ----
V0 = R*(b*cfg.r_rad + Tf)/K + K*cfg.r_rad;
[to, wo] = motor_rk4(v2, [0; cfg.t_ref; cfg.stopTime], [0; V0; V0], cfg.stopTime, false, [cfg.t_load cfg.TL]);
wOpen = min(wo(to >= cfg.t_load));
fprintf("制御なし：%.1f V をかけ続けると、負荷で %.1f rad/s まで下がる（%.1f%%）\n", V0, wOpen, (1 - wOpen/cfg.r_rad)*100)

% ---- λ とアンチワインドアップの 2×2 を、まとめて動かす ----
lam2   = [0.02 0.02 0.01 0.01]';
method = ["clamping" "none" "clamping" "none"]';
clear in m
for k = 4:-1:1
    in(k) = speed_input(v2, gainP(lam2(k)), gainI(lam2(k)), cfg);
    in(k) = setBlockParameter(in(k), "speed_pi/PID Controller", "AntiWindupMode", method(k));
end
out4 = sim(in, "ShowProgress", "off");
for k = 4:-1:1
    m(k) = evaluate(out4(k), cfg);
end
designTable = [table(lam2, method, VariableNames=["lambda_s" "antiWindup"]), struct2table(m(:))];
designTable.ok = meets_spec(m(:), cfg.spec);
disp(designTable)

% ---- 選んだ設計 ----
P = gainP(cfg.lam);
I = gainI(cfg.lam);
fprintf("選んだ設計：λ = %g 秒、P = %.4f、I = %.4f、clamping\n", cfg.lam, P, I)
