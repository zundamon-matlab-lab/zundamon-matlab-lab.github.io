%% ボード線図を測り、フィードバックの安定余裕を調べる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」
%
% DCモーターを例に、次のことをする。
%   1. 正弦波の電圧で揺らした記録（CSV 8 個）から、倍率と位相を不確かさつきで読む
%   2. モーターのモデル（伝達関数）のボード線図と重ねて、合っているかを確かめる
%   3. PI 制御のゲインの組ごとに、安定余裕・行き過ぎ・落ち着く時間を表にする
%   4. 表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の装置で使うときは、下の「設定」と「モデル」を書きかえる。
% 必要なもの：MATLAB R2022a 以降。Control System Toolbox は使わない。

clearvars
close all

%% 設定
cfg.files         = fullfile("data", compose("meas_%02d.csv", 1:8));   % 列は t [s]、u [V]、y [rad/s]
cfg.w             = [0.5 1 2 5 10 20 50 100];      % ファイルの順の、揺らした角周波数 [rad/s]
cfg.settleSeconds = 5;                             % はじめの、使わない時間 [s]
cfg.gains         = [1 1; 1 2; 1 4; 10 50];        % くらべる PI のゲイン [Kp Ki]
cfg.chosen        = 2;                             % 図に出す組（上から何番目か）
cfg.target        = 40;                            % 目標の回転の速さ [rad/s]
cfg.resultFolder  = "results";                     % 結果を入れるフォルダー

%% モデル（分子と分母の係数。s の次数が高い順）
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;      % モーター（34本目と同じ）
motor.num = K;                                     % G(s) = K / ((L s + R)(J s + b) + K^2)
motor.den = conv([L R], [J b]) + [0 0 K^2];
sensor.num = 1;                                    % センサーの遅れ H(s) = 1/(0.01 s + 1)
sensor.den = [0.01 1];
fprintf("モーターの極：%s\n", join(compose("%.4f", sort(roots(motor.den))'), "、"))

%% 1. 測ったデータから、ボード線図の点を読む
T = measureResponse(cfg.files, cfg.w, cfg.settleSeconds);
H = freqResponse(motor.num, motor.den, T.w);
T.modelGain  = abs(H);
T.modelPhase = rad2deg(unwrap(angle(H)));
T.gainGap  = (T.gain - T.modelGain)./T.gainError;            % モデルとの差が、不確かさの何倍か
T.phaseGap = (T.phase - T.modelPhase)./T.phaseError;
disp(T)

%% 2. ゲインの組ごとに、余裕とステップ応答を調べる
n = size(cfg.gains, 1);
values = zeros(n, 6);
stable = false(n, 1);
time = (0:0.0005:5)';
step40 = zeros(numel(time), n);
for k = 1:n
    ctrl.num = cfg.gains(k, :);                              % PI 制御 C(s) = Kp + Ki/s = (Kp s + Ki)/s
    ctrl.den = [1 0];
    loop.num = conv(conv(ctrl.num, motor.num), sensor.num);  % 一巡伝達関数 C G H
    loop.den = conv(conv(ctrl.den, motor.den), sensor.den);
    M = stabilityMargins(loop.num, loop.den);
    closed.num = conv(conv(ctrl.num, motor.num), sensor.den);  % 目標から速さまで C G/(1 + C G H)
    closed.den = loop.den + [zeros(1, numel(loop.den) - numel(loop.num)) loop.num];
    [y, m] = stepResponse(closed.num, closed.den, time);
    values(k, :) = [cfg.gains(k, :) M.gainMargin M.phaseMargin m.overshoot m.settling];
    stable(k) = M.stable;
    step40(:, k) = cfg.target*y;
    if k == cfg.chosen
        chosen = struct("loop", loop, "margins", M);
    end
end
design = array2table(values, VariableNames=["Kp" "Ki" "gainMargin" "phaseMargin_deg" "overshoot_pct" "settling_s"]);
design.stable = stable;
disp(design)

%% 3. 図
fig = figure(Units="centimeters", Position=[2 2 17 18], Color="w");
layout = tiledlayout(fig, 3, 2, TileSpacing="compact", Padding="compact");
blue = [0 0.45 0.74];
red  = [0.85 0.33 0.1];
w = logspace(-1, 3, 800)';
G = freqResponse(motor.num, motor.den, w);
C = freqResponse(chosen.loop.num, chosen.loop.den, w);
M = chosen.margins;

ax = nexttile(layout, 1);
semilogx(ax, w, 20*log10(abs(G)), "-", T.w, 20*log10(T.gain), "o", Color=blue, MarkerFaceColor="w", LineWidth=1.2)
xlim(ax, w([1 end]))
ylabel(ax, "ゲイン [dB]")
title(ax, "モーター：線はモデル、○は測った点", FontWeight="normal")

ax = nexttile(layout, 3);
semilogx(ax, w, rad2deg(unwrap(angle(G))), "-", Color=blue, LineWidth=1.2)
hold(ax, "on")
errorbar(ax, T.w, T.phase, 2*T.phaseError, "o", Color=blue, MarkerFaceColor="w", LineWidth=1.2)
xlim(ax, w([1 end]))
ylabel(ax, "位相 [度]")
xlabel(ax, "角周波数 [rad/s]")

ax = nexttile(layout, 2);
semilogx(ax, w, 20*log10(abs(C)), "-", Color=red, LineWidth=1.2)
xlim(ax, w([1 end]))
yline(ax, 0, "-", Color=[0.4 0.4 0.4])
xline(ax, [M.wPhase M.wGain], "--", Color=[0.4 0.4 0.4])
title(ax, sprintf("一巡：ゲイン余裕 %.1f 倍、位相余裕 %.1f 度", M.gainMargin, M.phaseMargin), FontWeight="normal")

ax = nexttile(layout, 4);
semilogx(ax, w, rad2deg(unwrap(angle(C))), "-", Color=red, LineWidth=1.2)
xlim(ax, w([1 end]))
yline(ax, -180, "-", Color=[0.4 0.4 0.4])
xline(ax, [M.wPhase M.wGain], "--", Color=[0.4 0.4 0.4])
xlabel(ax, "角周波数 [rad/s]")

ax = nexttile(layout, 5, [1 2]);
styles = ["-" "--" "-." ":"];
hold(ax, "on")
for k = 1:n
    plot(ax, time, step40(:, k), styles(mod(k - 1, 4) + 1), LineWidth=1.3)
end
yline(ax, cfg.target, "-", Color=[0.4 0.4 0.4])
xlim(ax, [0 1.5])
ylim(ax, [0 2*cfg.target])
xlabel(ax, "時間 [s]")
ylabel(ax, "回転の速さ [rad/s]")
legend(ax, compose("Kp = %g、Ki = %g", cfg.gains), Location="northoutside", Orientation="horizontal", Box="off")
set(findobj(fig, Type="axes"), FontSize=10, Box="on", XGrid="on", YGrid="on")

%% 4. 表・図・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(T, fullfile(cfg.resultFolder, "measured_bode.csv"))
writetable(design, fullfile(cfg.resultFolder, "gain_table.csv"))
exportgraphics(fig, fullfile(cfg.resultFolder, "bode.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "bode.png"), Resolution=300)
run = struct("date", string(datetime("now")), "matlab", string(version), "settings", cfg, ...
    "motor", motor, "sensor", sensor);
writelines(jsonencode(run, PrettyPrint=true), fullfile(cfg.resultFolder, "run_info.json"))
fprintf("%s に保存しました。\n", cfg.resultFolder)
