% モデルを確かめて直す（説明用の例。Simulink を使わない版で、GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s3_validate.m と同じ計算。sim('motor_v1')・sim('motor_v2') のかわりに、models/motor_rk4.m で同じ式を解く
% s2_identify_nosim.m のあとに動かす
addpath('models')
% ---- motor_v1 の数 ----
motor_params_v1
v1 = struct('R', R, 'L', L, 'K', K, 'J', J, 'b', b, 'Tf', 0);   % 粘性摩擦だけ（クーロン摩擦 0）
% ---- 4つの電圧で動かして、ずれの大きさ（RMSE）を出す ----
% motor_rk4 は、電圧を列に並べると、列ごとに別のシミュレーションをする（4つまとめて動かす）
tk = T.t;                        % 時刻はどのファイルも同じ（0〜0.6 秒、1 ms ごと）
Vall = zeros(numel(tk), 4);  Wall = zeros(numel(tk), 4);
for k = 1:4
    Tk = read_csv(sprintf('data/step_%02dV.csv', Vs(k)));
    Vall(:, k) = Tk.V;  Wall(:, k) = Tk.w;
end
[ts, ws1] = motor_rk4(v1, tk, Vall, 0.6);              % sim('motor_v1') のかわり
figure; plot(tk, Wall, '.', ts, ws1)
rmse1 = sqrt(mean((interp1(ts, ws1, tk) - Wall).^2))   % 1.32  0.80  0.98  1.66
Km1 = K/(R*b1 + K^2);            % 答え合わせ：落ち着く速さは Km1 × 電圧
[Km1*Vs; ws1(end, :)]
% ---- 惰性試験で確かめる（電流 0 なので、回転の式だけを ode45 で解く） ----
C = read_csv('data/coast.csv');
keep = C.t >= 0.5;
tc = C.t(keep) - 0.5;  wc = C.w(keep);
f1 = @(t, w) -b1*w/J1;
[~, w1] = ode45(f1, tc, wc(1));
figure; plot(tc, wc, tc, w1)
sqrt(mean((w1 - wc).^2))         % 38.5（いつまでたっても止まらない）
% ---- クーロン摩擦を足して、b・Tf・J を求め直す（v2） ----
p = polyfit(wss, K*iss, 1);
b = p(1), Tf = p(2)              % 4.0319e-06、0.0010015
f = @(t, w, J) (-b*w - Tf*(w > 0))/J;
wmodel = @(J) max(coast_sim(f, J, tc, wc(1)), 0);
E = @(J) sum((wmodel(J) - wc).^2);
[J2, Emin, exitflag] = fminsearch(E, J1)
w2 = wmodel(J2);
figure; plot(tc, wc, tc, w1, tc, w2)
sqrt(mean((w2 - wc).^2))         % 0.50
% ---- motor_v2 を4つの電圧で動かす ----
motor_params_v2
v2 = struct('R', R, 'L', L, 'K', K, 'J', J, 'b', b, 'Tf', Tf);
[ts, ws2] = motor_rk4(v2, tk, Vall, 0.6);              % sim('motor_v2') のかわり
rmse2 = sqrt(mean((interp1(ts, ws2, tk) - Wall).^2))   % 0.49  0.49  0.51  0.53
% ---- 確かめ用のデータ（作るのに使っていない）で v1 と v2 を比べる ----
Tv = read_csv('data/val.csv');
[tv, wv1] = motor_rk4(v1, Tv.t, Tv.V, 1.4);
[tv, wv2] = motor_rk4(v2, Tv.t, Tv.V, 1.4);
wv1 = interp1(tv, wv1, Tv.t);
wv2 = interp1(tv, wv2, Tv.t);
rmse_val = [sqrt(mean((wv1 - Tv.w).^2)), sqrt(mean((wv2 - Tv.w).^2))]   % 1.37  0.53
figure; plot(Tv.t, Tv.w, '.', Tv.t, wv1, Tv.t, wv2)
legend('測ったデータ', 'v1', 'v2')
figure; plot(Tv.t, Tv.w - wv2)   % 残差（測った値 - v2）
% ---- 感度：カタログから決めた L を2倍にしてみる（12 V のデータ） ----
v2L = v2;  v2L.L = 2.0e-3;
[ts, wb] = motor_rk4(v2L, tk, Vall(:, 4), 0.6);
max(abs(wb - ws2(:, 4)))         % 3.95（400 の約 1%）
% ---- つまずき：From Workspace の内挿をオンのままにすると（12 V、v2） ----
[ts, wl] = motor_rk4(v2, tk, Vall(:, 4), 0.6, true);   % true：点と点の間を直線で結ぶ
sqrt(mean((interp1(ts, wl, tk) - Wall(:, 4)).^2))      % 0.53 → 0.88
