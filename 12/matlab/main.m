%% 測定データを積分・微分する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」
%
% 台車の位置（測距センサー）と加速度（加速度センサー）を同時に測ったデータから、
%   1. 位置を微分して速度を求める。窓の幅は、データだけから選ぶ
%   2. 加速度を積分して速度と位置を求める。止まっている時間で、センサーのずれを引く
%   3. 2 つの方法の速度が、不確かさの範囲で合うかを確かめる
%   4. 表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえ、cartMotion を使う行を消す。
% 必要なもの：MATLAB R2022a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file         = fullfile("data", "cart.csv");   % time [s]、position [m]、acceleration [m/s^2]
cfg.windows      = [0.1 0.2 0.3 0.4 0.6 0.8 1 1.2 1.5 2];   % 微分の窓の候補 [s]
cfg.rest         = [0 2; 14 20];                   % 台車が止まっている時間 [始まり 終わり] [s]
cfg.resultFolder = "results";                      % 結果を入れるフォルダー

%% 0. 動画の例（1 秒ごとに測った電力 → 電力量）
P = [0 20 40 60 60 60 60 60 40 20 0];              % [W]
E = integrateSignal(0:10, P);
fprintf("電力量 %.0f J = %.4f Wh\n", E.once(end), E.once(end)/3600)

%% 1. 位置を微分して速度へ
D = readtable(cfg.file);
t = D.time;
[window, choice] = chooseDerivativeWindow(t, D.position, cfg.windows);
[v, vError, noise] = differentiateSignal(t, D.position, window);
disp(choice)
fprintf("窓の幅は %g 秒。位置のばらつきは %.1f mm、速度の不確かさは %.1f mm/s\n", ...
    window, 1000*noise, 1000*median(vError))

%% 2. 加速度を積分して速度と位置へ
raw = integrateSignal(t, D.acceleration);          % ずれを引かないとき
[fixed, info] = integrateSignal(t, D.acceleration, cfg.rest);
fprintf("加速度のずれ %.4f ± %.4f m/s^2（止まっている %d 点から）\n", info.offset, info.offsetError, info.restPoints)
fprintf("最後の位置：引かないと %.2f m、引くと %.2f ± %.2f m（測った位置 %.3f m）\n", ...
    raw.twice(end), fixed.twice(end), fixed.twiceError(end), D.position(end))

%% 3. 2 つの速度をくらべる
gap = v - fixed.once;
gapError = hypot(vError, fixed.onceError);
fprintf("2 つの速度の差が、不確かさの 2 倍に入る割合 %.0f%%\n", 100*mean(abs(gap) <= 2*gapError))

truth = cartMotion(t);                             % 例だから、本当の速度がわかる
rmse = @(y) 1000*sqrt(mean((y - truth).^2));
methods = ["gradient だけ"; "11 点の移動平均 + gradient（動画）"; "窓 " + window + " 秒の 2 次の当てはめ"; ...
    "加速度の積分（ずれを引かない）"; "加速度の積分（ずれを引く）"];
rmse_mm_s = [rmse(gradient(D.position, t)); rmse(gradient(movmean(D.position, 11), t)); rmse(v); ...
    rmse(raw.once); rmse(fixed.once)];
comparison = table(methods, rmse_mm_s);
disp(comparison)

%% 4. 図
fig = figure(Units="centimeters", Position=[2 2 15 19], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
blue = [0 0.45 0.74];
red  = [0.85 0.33 0.1];

ax = nexttile(layout);
hold(ax, "on")
plot(ax, t, gradient(D.position, t), "-", Color=[0.82 0.82 0.82])
plot(ax, t, fixed.once, "-", Color=red, LineWidth=1.5)
plot(ax, t, v, "-", Color=blue, LineWidth=1.5)
plot(ax, t, truth, "k--", LineWidth=1)
xlabel(ax, "時間 [s]")
ylabel(ax, "速度 [m/s]")
legend(ax, ["位置に gradient だけ" "加速度を積分" "位置を微分" "本当の速度"], Location="northeast", Box="off")

ax = nexttile(layout);
actual = arrayfun(@(w) rmse(differentiateSignal(t, D.position, w)), cfg.windows);
loglog(ax, choice.window, 1000*choice.noise, "v--", choice.window, 1000*choice.bias, "^--", ...
    choice.window, 1000*choice.total, "o-", cfg.windows, actual, "kx", LineWidth=1.2)
xline(ax, window, "-", Color=[0.5 0.5 0.5])
xlim(ax, [0.8*min(cfg.windows) 1.25*max(cfg.windows)])
xlabel(ax, "窓の幅 [s]")
ylabel(ax, "速度の誤差 [mm/s]")
legend(ax, ["ばらつき" "なまり" "合わせた見積もり" "本当の誤差"], ...
    Location="northoutside", Orientation="horizontal", Box="off")

ax = nexttile(layout);
hold(ax, "on")
fill(ax, [t; flipud(t)], [fixed.twice - 2*fixed.twiceError; flipud(fixed.twice + 2*fixed.twiceError)], ...
    red, FaceAlpha=0.2, EdgeColor="none")
plot(ax, t, raw.twice, ":", Color=red, LineWidth=1.5)
plot(ax, t, fixed.twice, "-", Color=red, LineWidth=1.5)
plot(ax, t, D.position, "-", Color=blue, LineWidth=1.5)
xlabel(ax, "時間 [s]")
ylabel(ax, "位置 [m]")
legend(ax, ["不確かさの 2 倍" "2 回積分（ずれを引かない）" "2 回積分（ずれを引く）" "測った位置"], ...
    Location="northwest", Box="off")
set(findobj(fig, Type="axes"), FontSize=10, Box="on", XGrid="on", YGrid="on")

%% 5. 表・図・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
motion = table(t, v, vError, fixed.once, fixed.onceError, VariableNames= ...
    ["time_s" "velocity_from_position" "error1" "velocity_from_acceleration" "error2"]);
writetable(motion, fullfile(cfg.resultFolder, "velocity.csv"))
writetable(choice, fullfile(cfg.resultFolder, "window_choice.csv"))
writetable(comparison, fullfile(cfg.resultFolder, "comparison.csv"), Encoding="UTF-8")
exportgraphics(fig, fullfile(cfg.resultFolder, "motion.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "motion.png"), Resolution=300)
run = struct("date", string(datetime("now")), "matlab", string(version), "settings", cfg, "window", window);
writelines(jsonencode(run, PrettyPrint=true), fullfile(cfg.resultFolder, "run_info.json"))
fprintf("%s に保存しました。\n", cfg.resultFolder)

%% この下は、例のデータの答え（自分のデータを使うときは要らない）
function v = cartMotion(t)
% 2〜6 秒で 1 m 進み、8〜12 秒で戻る台車の、本当の速度 [m/s]
s = @(t0) min(max((t - t0)/4, 0), 1);
speed = @(s) (30*s.^2 - 60*s.^3 + 30*s.^4)/4;
v = speed(s(2)) - speed(s(8));
end
