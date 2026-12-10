% モデルを確かめて直す：v1 を確かめる → 惰性試験で v2 に直す → 確かめ用のデータで比べる（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% Simulink のモデル motor_v1.slx と motor_v2.slx が要る（models/ に保存しておく）。s2_identify.m のあとに動かす
% ---- motor_v1 を 12 V のデータで動かす ----
motor_params_v1
Vin = timeseries(T.V, T.t);
out = sim('motor_v1');
figure
plot(T.t, T.w); hold on
plot(out.w_sim.Time, out.w_sim.Data)
hold off
Km1 = K/(R*b1 + K^2);            % 答え合わせ：落ち着く速さは Km1 × 12 V
[Km1*12, out.w_sim.Data(end)]
% ---- 4つの電圧で動かして、ずれの大きさ（RMSE）を出す ----
rmse1 = zeros(1, 4);
figure
for k = 1:4
    fn = sprintf('data/step_%02dV.csv', Vs(k));
    Tk = readtable(fn);
    Vin = timeseries(Tk.V, Tk.t);
    out = sim('motor_v1');
    plot(Tk.t, Tk.w); hold on
    plot(out.w_sim.Time, out.w_sim.Data)
    ws = interp1(out.w_sim.Time, out.w_sim.Data, Tk.t);
    rmse1(k) = sqrt(mean((ws - Tk.w).^2));
end
hold off
rmse1                            % 1.32  0.80  0.98  1.66
% ---- 惰性試験で確かめる（電流 0 なので、回転の式だけを ode45 で解く） ----
C = readtable('data/coast.csv');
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
rmse2 = zeros(1, 4);
for k = 1:4
    fn = sprintf('data/step_%02dV.csv', Vs(k));
    Tk = readtable(fn);
    Vin = timeseries(Tk.V, Tk.t);
    out = sim('motor_v2');
    ws = interp1(out.w_sim.Time, out.w_sim.Data, Tk.t);
    rmse2(k) = sqrt(mean((ws - Tk.w).^2));
end
rmse2                            % 0.49  0.49  0.51  0.53
% ---- 確かめ用のデータ（作るのに使っていない）で v1 と v2 を比べる ----
Tv = readtable('data/val.csv');
Vin = timeseries(Tv.V, Tv.t);
motor_params_v1
out1 = sim('motor_v1', 'StopTime', '1.4');
motor_params_v2
out2 = sim('motor_v2', 'StopTime', '1.4');
wv1 = interp1(out1.w_sim.Time, out1.w_sim.Data, Tv.t);
wv2 = interp1(out2.w_sim.Time, out2.w_sim.Data, Tv.t);
rmse_val = [sqrt(mean((wv1 - Tv.w).^2)), sqrt(mean((wv2 - Tv.w).^2))]   % 1.37  0.53
figure; plot(Tv.t, Tv.w, '.', Tv.t, wv1, Tv.t, wv2)
legend('測ったデータ', 'v1', 'v2')
figure; plot(Tv.t, Tv.w - wv2)   % 残差（測った値 - v2）
% ---- 感度：カタログから決めた L を2倍にしてみる（12 V のデータ） ----
Vin = timeseries(T.V, T.t);
outA = sim('motor_v2');
L = 2.0e-3;
outB = sim('motor_v2');
L = 1.0e-3;                      % 元に戻す
wa = interp1(outA.w_sim.Time, outA.w_sim.Data, T.t);
wb = interp1(outB.w_sim.Time, outB.w_sim.Data, T.t);
max(abs(wb - wa))                % 3.95（400 の約 1%）
