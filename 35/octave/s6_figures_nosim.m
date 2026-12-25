% 論文・発表用の図と表を作る（説明用の例。Simulink を使わない版で、GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s6_figures.m と同じ図と表。tiledlayout・fontsize・exportgraphics・struct2table・writetable を使わない形にした
% s5_robust_nosim.m のあとに動かす（m はばらつき 100 回の結果）
addpath('models')
if ~exist('results', 'dir')
    mkdir('results')
end
% ---- 選んだ設計（λ = 0.01、clamping）で動かす ----
lam = 0.01;
P = taum/(Km*lam);  I = 1/(Km*lam);
[t, w, u] = speed_pi_rk4(v2, P, I);              % sim('speed_pi') のかわり
% ---- 速さ（rpm）と電圧を上下に並べた図 ----
f = figure;
subplot(2, 1, 1)                                 % tiledlayout(2, 1) と nexttile のかわり
plot(t, w*60/(2*pi))
yline(2000*[0.98 1.02], '--')
ylabel('回転数 [rpm]')
subplot(2, 1, 2)
plot(t, u)
yline([-12 12], ':')
xlabel('時間 [s]')
ylabel('電圧 [V]')
set(findall(f, '-property', 'FontSize'), 'FontSize', 9)   % fontsize(f, 9, 'points') のかわり
print(f, 'results/step_response.pdf', '-dpdf')            % exportgraphics のかわり
% ---- 表：ばらつき 100 回の評価を CSV に（struct2table・writetable のかわり） ----
fid = fopen('results/metrics.csv', 'w');
fprintf(fid, 'rise,os,ts,drop,rec\n');
fprintf(fid, '%.4f,%.4f,%.4f,%.4f,%.4f\n', [[m.rise]; [m.os]; [m.ts]; [m.drop]; [m.rec]]);
fclose(fid);
% ---- 表：要求仕様と結果を並べる ----
mf = step_metrics(t, w, 209.44, 0.1, 0.4);
item = {'rise [s]'; 'overshoot [%]'; 'settling [s]'; 'drop [%]'; 'recovery [s]'};
target = [0.05; 5; 0.15; 3; 0.1];                % 要求仕様（以下）
result = [mf.rise; mf.os; mf.ts; mf.drop; mf.rec];
pass = result <= target;
fid = fopen('results/requirements.csv', 'w');
fprintf(fid, 'item,target,result,pass\n');
for k = 1:numel(item)
    fprintf(fid, '%s,%g,%.4f,%d\n', item{k}, target(k), result(k), pass(k));
    fprintf('%-14s %6g  %8.4f  %d\n', item{k}, target(k), result(k), pass(k));
end
fclose(fid);
