%% s5：Simulink を何度も動かす。λ を6つ・部品のばらつき・J だけを変える（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s4_design.m のあとに動かす
fprintf("\n---- s5 ばらつき ----\n")

% ---- λ を変える ----
clear in m
for k = numel(cfg.lams):-1:1
    in(k) = speed_input(v2, gainP(cfg.lams(k)), gainI(cfg.lams(k)), cfg);
end
out = sim(in, "ShowProgress", "off");
for k = numel(cfg.lams):-1:1
    m(k) = evaluate(out(k), cfg);
end
lamTable = [table(cfg.lams', gainP(cfg.lams'), gainI(cfg.lams'), VariableNames=["lambda_s" "P" "I"]), struct2table(m(:))];
lamTable.ok = meets_spec(m(:), cfg.spec);
disp(lamTable)

% ---- 部品のばらつき（モンテカルロ法）。P と I は選んだ設計のまま ----
rng(0, "twister")                         % 毎回同じ乱数にする
nm = cfg.nMonteCarlo;
scaleRKJ = 1 + cfg.spread.*randn(nm, 3);  % R・K・J の倍率
writetable(array2table(scaleRKJ, VariableNames=["R" "K" "J"]), "results/mc_params.csv")
clear in m
for k = nm:-1:1
    vk = v2;
    vk.R = v2.R*scaleRKJ(k, 1);
    vk.K = v2.K*scaleRKJ(k, 2);
    vk.J = v2.J*scaleRKJ(k, 3);
    in(k) = speed_input(vk, P, I, cfg);
end
out = sim(in, "ShowProgress", "off");
for k = nm:-1:1
    m(k) = evaluate(out(k), cfg);
end
mc = struct2table(m(:));
mc.ok = meets_spec(m(:), cfg.spec);
nOk = nnz(mc.ok);
if nOk == 0                               % 片側 95% の下限（クロッパー・ピアソンの方法）
    lower = 0;
else
    lower = betaincinv(0.05, nOk, nm - nOk + 1);
end
fprintf("合格 %d / %d 回。本当の合格率は %.1f%% より上、と言える（片側 95%%）\n", nOk, nm, 100*lower)
fprintf("立ち上がり %.4f〜%.4f 秒（平均 %.4f）、整定 %.3f〜%.3f 秒、落ち込み %.2f〜%.2f%%\n\n", ...
    min(mc.rise), max(mc.rise), mean(mc.rise), min(mc.ts), max(mc.ts), min(mc.drop), max(mc.drop))

% ---- J だけを変える ----
clear in m
for k = numel(cfg.J_scale):-1:1
    vk = v2;
    vk.J = v2.J*cfg.J_scale(k);
    in(k) = speed_input(vk, P, I, cfg);
end
out = sim(in, "ShowProgress", "off");
for k = numel(cfg.J_scale):-1:1
    m(k) = evaluate(out(k), cfg);
end
inertiaTable = table(cfg.J_scale', [m.rise]', meets_spec(m(:), cfg.spec), VariableNames=["J_scale" "rise_s" "ok"]);
disp(inertiaTable)
