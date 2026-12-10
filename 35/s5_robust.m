% スクリプトから Simulink を何度も動かす：λ を6つ・部品のばらつき 100 回・J だけを変える（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% Simulink のモデル speed_pi.slx が要る。s4_design.m のあとに動かす（P と I は λ = 0.01 の値のまま）
% ---- λ を6つ試す ----
clear in m                       % 前に動かしたときの入れ物と結果を消しておく
lams = [0.005 0.0075 0.01 0.015 0.02 0.03];
for k = numel(lams):-1:1
    Pk = taum/(Km*lams(k));
    Ik = 1/(Km*lams(k));
    in(k) = Simulink.SimulationInput('speed_pi');
    in(k) = setVariable(in(k), 'P', Pk);
    in(k) = setVariable(in(k), 'I', Ik);
end
out = sim(in);
for k = 1:numel(lams)
    wk = out(k).w_sim;
    m(k) = step_metrics(wk.Time, wk.Data, ...
                        209.44, 0.1, 0.4);
end
[lams' [m.rise]' [m.ts]' [m.drop]']   % λ・立ち上がり・整定・落ち込み [%]
% ---- 部品のばらつき（モンテカルロ法、100 回） ----
rng(0)
n = 100;
dR = 1 + 0.05*randn(n, 1);
dK = 1 + 0.03*randn(n, 1);
dJ = 1 + 0.10*randn(n, 1);
writematrix([dR dK dJ], 'results/mc_params.csv')
clear in
for k = n:-1:1
    in(k) = Simulink.SimulationInput('speed_pi');
    in(k) = setVariable(in(k), 'R', R*dR(k));
    in(k) = setVariable(in(k), 'K', K*dK(k));
    in(k) = setVariable(in(k), 'J', J*dJ(k));
end
out = sim(in);
for k = 1:n
    wk = out(k).w_sim;
    m(k) = step_metrics(wk.Time, wk.Data, ...
                        209.44, 0.1, 0.4);
end
histogram([m.rise])
xlabel('立ち上がり時間 [s]'); ylabel('回数')
[min([m.rise]) mean([m.rise]) max([m.rise])]   % いちばん悪い値も見る
ok = [m.rise] <= 0.05 & [m.os] <= 5 & [m.ts] <= 0.15 & [m.drop] <= 3 & [m.rec] <= 0.1;
sum(ok)                          % 要求を満たした回数
% ---- J だけを変える（ほかの値はそのまま） ----
mJ = [1 1.2 1.3 1.35 1.5 2];
clear in
for k = numel(mJ):-1:1
    in(k) = Simulink.SimulationInput('speed_pi');
    in(k) = setVariable(in(k), 'J', J*mJ(k));
end
out = sim(in);
for k = 1:numel(mJ)
    wk = out(k).w_sim;
    mj(k) = step_metrics(wk.Time, wk.Data, 209.44, 0.1, 0.4);
end
[mJ' [mj.rise]']                 % J の倍率・立ち上がり時間
