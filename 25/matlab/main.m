%% ばねの揺れ：測ったデータから減衰比を求め、共振の曲線を計算する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」
%
%   1. 質量・ばね・ダンパーから、固有の速さ・減衰比・臨界減衰を計算する
%   2. 自由に揺らしたデータ（CSV）から、減衰比と固有の速さを逆に求める
%   3. ダンパーの強さを変えて、止まるまでの時間をくらべる
%   4. 外から揺らす速さを変えて、振れ幅と遅れを計算し、手で解いた式とくらべる
%   5. 表（CSV）・図（PDF・PNG）・動く絵（GIF）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の装置で使うときは、下の「設定」と data の CSV を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
p.m = 1;                          % おもりの質量 [kg]
p.k = 100;                        % ばね定数 [N/m]
p.c = 2;                          % ダンパーの係数 [N·s/m]
cfg.dataFile   = fullfile("data", "free_decay.csv");   % 列は time_s [s] と position_mm [mm]
cfg.start      = 0.1;             % はじめに引っぱる長さ [m]
cfg.dampers    = [2 20 60];       % くらべるダンパーの係数 [N·s/m]
cfg.stopWithin = 1e-3;            % これより小さくなったら「止まった」とみなす [m]
cfg.force      = 1;               % 外から揺らす力の大きさ [N]
cfg.omega      = 2:0.5:20;        % 揺らす速さ [rad/s]
cfg.makeAnimation = true;         % 動く絵を作るか（数十秒かかることがある）
cfg.resultFolder  = "results";

if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end

%% 1. 揺れの特ちょう
q = springConstants(p);
fprintf("固有の速さ %.3f rad/s（%.3f Hz）、減衰比 %.3f、臨界減衰の c = %.1f\n", ...
    q.omega0, q.f0, q.zeta, q.cCritical)

%% 2. 測ったデータから求める
D = readtable(cfg.dataFile);
est = estimateDamping(D.time_s, D.position_mm);
fprintf("データから：固有の速さ %.3f rad/s、減衰比 %.4f（山と谷 %d 個を使用）\n", ...
    est.omega0, est.zeta, numel(est.size) + 1)
fprintf("質量が %.2f kg なら：ばね定数 %.1f N/m、ダンパーの係数 %.2f N·s/m\n", ...
    p.m, p.m*est.omega0^2, 2*est.decayRate*p.m)

%% 3. ダンパーの強さをくらべる
t = (0:0.001:5)';
stopTime = nan(numel(cfg.dampers), 1);
for i = numel(cfg.dampers):-1:1
    trial = p;
    trial.c = cfg.dampers(i);
    runs(i).name = "c = " + trial.c;
    runs(i).data = simulateSpring(trial, t, cfg.start, 0);
    last = find(abs(runs(i).data.position) >= cfg.stopWithin, 1, "last");
    if last < numel(t)
        stopTime(i) = t(last + 1);
    end
end
stops = table(cfg.dampers', cfg.dampers'/q.cCritical, stopTime, VariableNames=["c" "zeta" "stopTime_s"]);
disp(stops)

%% 4. 外から揺らす
R = harmonicResponse(p, cfg.force, cfg.omega);
[biggest, i] = max(R.amplitude);
fprintf("振れ幅の最大 %.2f mm（%.1f rad/s）。ゆっくり押したとき（F0/k）の %.1f 倍\n", ...
    biggest*1e3, R.omega(i), biggest/(cfg.force/p.k))
fprintf("手で解いた式とのずれは、最大で %.1e m\n", max(abs(R.amplitude - R.amplitudeExact)))

%% 5. 残す
writetable(stops, fullfile(cfg.resultFolder, "dampers.csv"))
writetable(R, fullfile(cfg.resultFolder, "response.csv"))
fig = plotSpringStudy(D, est, runs, R);
exportgraphics(fig, fullfile(cfg.resultFolder, "spring.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "spring.png"), Resolution=300)
if cfg.makeAnimation
    saveSpringAnimation(fullfile(cfg.resultFolder, "spring.gif"), simulateSpring(p, 0:0.01:3, cfg.start, 0))
end
fprintf("%s に保存しました。\n", cfg.resultFolder)
