% 何度も計算する：λ を6つ・部品のばらつき 100 回・J だけを変える（説明用の例。Simulink を使わない版で、GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s5_robust.m と同じ計算。SimulationInput を並べて sim(in) で動かすかわりに、
% speed_pi_rk4 に値を並べて渡す（列ごとに1つのシミュレーション）。s4_design_nosim.m のあとに動かす
addpath('models')
if ~exist('results', 'dir')
    mkdir('results')
end
% ---- λ を6つ試す ----
clear m                          % 前に動かしたときの結果を消しておく
lams = [0.005 0.0075 0.01 0.015 0.02 0.03];
[t, w] = speed_pi_rk4(v2, taum./(Km*lams), 1./(Km*lams));
for k = 1:numel(lams)
    m(k) = step_metrics(t, w(:, k), 209.44, 0.1, 0.4);
end
[lams' (taum./(Km*lams))' (1./(Km*lams))' [m.rise]' [m.ts]' [m.drop]']   % λ・P・I・立ち上がり・整定・落ち込み [%]
% ---- 部品のばらつき（モンテカルロ法、100 回）。P と I は λ = 0.01 のまま ----
rng(0)
n = 100;
dR = 1 + 0.05*randn(n, 1);
dK = 1 + 0.03*randn(n, 1);
dJ = 1 + 0.10*randn(n, 1);
fid = fopen('results/mc_params.csv', 'w');       % writematrix のかわり
fprintf(fid, '%.6f,%.6f,%.6f\n', [dR dK dJ]');
fclose(fid);
vm = v2;
vm.R = R*dR;  vm.K = K*dK;  vm.J = J*dJ;          % 100 台分の数を並べる
[t, w] = speed_pi_rk4(vm, P, I);
for k = 1:n
    m(k) = step_metrics(t, w(:, k), 209.44, 0.1, 0.4);
end
figure
hist([m.rise], 0.0365:0.001:0.0505)               % MATLAB なら histogram([m.rise])
xlabel('立ち上がり時間 [s]'); ylabel('回数')
[min([m.rise]) mean([m.rise]) max([m.rise])]      % いちばん悪い値も見る
[min([m.ts]) mean([m.ts]) max([m.ts])]
[min([m.drop]) mean([m.drop]) max([m.drop])]
ok = [m.rise] <= 0.05 & [m.os] <= 5 & [m.ts] <= 0.15 & [m.drop] <= 3 & [m.rec] <= 0.1;
sum(ok)                          % 要求を満たした回数
% ---- J だけを変える（ほかの値はそのまま） ----
mJ = [1 1.2 1.3 1.35 1.5 2];
vj = v2;
vj.J = J*mJ;
[t, w] = speed_pi_rk4(vj, P, I);
for k = 1:numel(mJ)
    mj(k) = step_metrics(t, w(:, k), 209.44, 0.1, 0.4);
end
[mJ' [mj.rise]']                 % J の倍率・立ち上がり時間
