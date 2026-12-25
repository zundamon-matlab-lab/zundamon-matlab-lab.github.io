%% s3：モデルを確かめて直す。v1 を確かめる → 惰性試験で v2 に直す → 確かめ用のデータで比べる（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s2_identify.m のあとに動かす。Simulink のモデル motor_v1・motor_v2 を使う
fprintf("\n---- s3 確かめ ----\n")
rmse = @(e) sqrt(mean(e.^2));

% ---- motor_v1 を4つの電圧で動かして、ずれの大きさ（RMSE）を出す ----
rmse1 = zeros(1, n);
for k = 1:n
    w1 = run_motor("motor_v1", v1, stepData{k}.t, stepData{k}.V, cfg);
    rmse1(k) = rmse(w1 - stepData{k}.w);
end
Km1 = K/(R*b1 + K^2);                     % つなぎまちがいの確かめ：落ち着く速さは Km1 × 電圧
fprintf("答え合わせ：12 V で落ち着く速さ 式 %.1f、Simulink %.1f rad/s\n", Km1*12, w1(end))

% ---- 惰性試験で確かめる（電流 0 なので、回転の式だけを ode45 で解く） ----
keep = C.t >= 0.5;
tc = C.t(keep) - 0.5;
wc = C.w(keep);
[~, coast1] = ode45(@(t, w) -b1*w/J1, tc, wc(1));

% ---- クーロン摩擦を足して、b・Tf・J を求め直す（v2） ----
p  = polyfit(wss, K*iss, 1);              % 摩擦のトルク = b × 速さ + Tf
b  = p(1);
Tf = p(2);
f  = @(t, w, J) (-b*w - Tf*(w > 0))/J;    % 回っている間だけクーロン摩擦がかかる
wmodel = @(J) max(coast_sim(f, J, tc, wc(1)), 0);
[J2, Emin, exitflag] = fminsearch(@(J) sum((wmodel(J) - wc).^2), J1);
coast2 = wmodel(J2);
v2 = struct("R", R, "L", cfg.L_catalog, "K", K, "J", J2, "b", b, "Tf", Tf);
fprintf("v2：b = %.4g、Tf = %.4g N·m、J2 = %.4g kg·m²（exitflag = %d）\n", b, Tf, J2, exitflag)

% ---- motor_v2 を4つの電圧で動かす ----
rmse2 = zeros(1, n);
stepSim = cell(1, n);
for k = 1:n
    stepSim{k} = run_motor("motor_v2", v2, stepData{k}.t, stepData{k}.V, cfg);
    rmse2(k) = rmse(stepSim{k} - stepData{k}.w);
end

% ---- 確かめ用のデータ（作るのに使っていない）で v1 と v2 を比べる ----
wv1 = run_motor("motor_v1", v1, Tv.t, Tv.V, cfg);
wv2 = run_motor("motor_v2", v2, Tv.t, Tv.V, cfg);
rmseTable = table(["3 V"; "6 V"; "9 V"; "12 V"; "惰性試験"; "確かめ用"], ...
    [rmse1'; rmse(coast1 - wc); rmse(wv1 - Tv.w)], [rmse2'; rmse(coast2 - wc); rmse(wv2 - Tv.w)], ...
    VariableNames=["test" "rmse_v1" "rmse_v2"]);
disp(rmseTable)

% ---- 感度：カタログから決めた L を2倍にしてみる（12 V のデータ） ----
v2L = v2;
v2L.L = 2*v2.L;
wL = run_motor("motor_v2", v2L, T.t, T.V, cfg);
gapL = max(abs(wL - stepSim{end}));
fprintf("L を 2 倍にしたときの速さの差：最大 %.2f rad/s\n", gapL)
