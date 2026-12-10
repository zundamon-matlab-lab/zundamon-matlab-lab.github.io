% 論文・発表用の図と表を作る（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% Simulink のモデル speed_pi.slx が要る。s5_robust.m のあとに動かす（m はばらつき 100 回の結果）
% ---- 選んだ設計（λ = 0.01、clamping）で動かす ----
lam = 0.01;
P = taum/(Km*lam);  I = 1/(Km*lam);
out = sim('speed_pi');
t = out.w_sim.Time;  w = out.w_sim.Data;  u = out.u_sim.Data;
% ---- 速さ（rpm）と電圧を上下に並べた図 ----
f = figure;
tiledlayout(2, 1)
nexttile
plot(t, w*60/(2*pi))
yline(2000*[0.98 1.02], '--')
ylabel('回転数 [rpm]')
nexttile
plot(t, u)
yline([-12 12], ':')
xlabel('時間 [s]')
ylabel('電圧 [V]')
fontsize(f, 9, 'points')
exportgraphics(f, 'results/step_response.pdf', ...
    'ContentType', 'vector')
% ---- 表：ばらつき 100 回の評価を CSV に ----
Tm = struct2table(m);
writetable(Tm, 'results/metrics.csv')
% ---- 表：要求仕様と結果を並べる ----
mf = step_metrics(t, w, 209.44, 0.1, 0.4);
item = {'rise [s]'; 'overshoot [%]'; 'settling [s]'; 'drop [%]'; 'recovery [s]'};
target = [0.05; 5; 0.15; 3; 0.1];       % 要求仕様（以下）
result = [mf.rise; mf.os; mf.ts; mf.drop; mf.rec];
pass = result <= target;
Treq = table(item, target, result, pass)
writetable(Treq, 'results/requirements.csv')
