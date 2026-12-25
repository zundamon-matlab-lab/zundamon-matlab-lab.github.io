%% s6：論文・発表用の図と表を作る（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s5_robust.m のあとに動かす
fprintf("\n---- s6 図と表 ----\n")
gray = [0.35 0.35 0.35];
blue = [0 0.3 0.6];
dot  = {"o", "Color", [0.35 0.6 0.85], "MarkerSize", 3};      % 測った値の点
thin = @(x) x(1:cfg.plotEvery:end);                           % 点は間引いて描く（線にかくれないように）

% ---- 図1：モデルの確かめ（電圧一定の試験・惰性試験・確かめ用のデータ） ----
fig1 = figure(Units="centimeters", Position=[2 2 17 11], Color="w");
layout = tiledlayout(fig1, 2, 2, TileSpacing="compact", Padding="compact");
ax = gobjects(1, 4);
ax(1) = nexttile(layout);
hold(ax(1), "on")
for k = 1:n
    plot(ax(1), thin(stepData{k}.t), thin(stepData{k}.w), dot{:})
    plot(ax(1), stepData{k}.t, stepSim{k}, "-", Color=blue, LineWidth=1)
    text(ax(1), 0.59, wss(k) + 22, Vs(k) + " V", HorizontalAlignment="right", FontSize=9)
end
ylim(ax(1), [-0.04 1.15]*max(wss))
title(ax(1), "(a) 電圧一定の試験", FontWeight="normal")
ax(2) = nexttile(layout);
plot(ax(2), thin(thin(tc)), thin(thin(wc)), dot{:})
hold(ax(2), "on")
plot(ax(2), tc, coast1, "--", Color=[0.8 0.3 0], LineWidth=1.2)
plot(ax(2), tc, coast2, "-", Color=blue, LineWidth=1.2)
legend(ax(2), ["測った値" "v1（粘性摩擦だけ）" "v2（クーロン摩擦も）"], Location="northeast", Box="off")
ylim(ax(2), [-0.04 1.15]*max(wss))
title(ax(2), "(b) 惰性試験", FontWeight="normal")
ax(3) = nexttile(layout);
plot(ax(3), thin(Tv.t), thin(Tv.w), dot{:})
hold(ax(3), "on")
plot(ax(3), Tv.t, wv2, "-", Color=blue, LineWidth=1)
legend(ax(3), ["測った値" "モデル v2"], Location="northeast", Box="off")
ylim(ax(3), [-0.04 1.15]*max(Tv.w))
title(ax(3), "(c) 確かめ用のデータ", FontWeight="normal")
ax(4) = nexttile(layout);
plot(ax(4), Tv.t, Tv.w - wv2, ".", Color=gray, MarkerSize=4)
yline(ax(4), 0, "-")
title(ax(4), "(d) 確かめ用の残差（測った値 − v2）", FontWeight="normal")
xlabel(ax, "時間 [s]")
ylabel(ax(1:3), "速さ [rad/s]")
ylabel(ax(4), "ずれ [rad/s]")
grid(ax, "on")
box(ax, "on")
set(ax, FontSize=9)
exportgraphics(fig1, "results/validation.pdf", ContentType="vector")
exportgraphics(fig1, "results/validation.png", Resolution=300)

% ---- 図2：選んだ設計の応答（回転数と電圧） ----
chosen = sim(speed_input(v2, P, I, cfg));
t = chosen.w_sim.Time;
w = chosen.w_sim.Data;
u = chosen.u_sim.Data;
rpm = 60/(2*pi);
fig2 = figure(Units="centimeters", Position=[2 2 12 11], Color="w");
layout = tiledlayout(fig2, 2, 1, TileSpacing="compact", Padding="compact");
ax2 = gobjects(1, 2);
ax2(1) = nexttile(layout);
plot(ax2(1), t, w*rpm, "-", Color=blue, LineWidth=1.2)
yline(ax2(1), cfg.r_rad*rpm*[0.98 1.02], "--", Color=gray)
xline(ax2(1), cfg.t_load, ":", "負荷", Color=gray, LabelOrientation="horizontal", LabelVerticalAlignment="bottom")
ylabel(ax2(1), "回転数 [rpm]")
ylim(ax2(1), [0 1.15*cfg.r_rad*rpm])
ax2(2) = nexttile(layout);
plot(ax2(2), chosen.u_sim.Time, u, "-", Color=[0.8 0.3 0], LineWidth=1.2)
yline(ax2(2), cfg.Vmax*[-1 1], ":", Color=gray)
ylim(ax2(2), 1.15*cfg.Vmax*[-1 1])
xlabel(ax2(2), "時間 [s]")
ylabel(ax2(2), "電圧 [V]")
linkaxes(ax2, "x")
grid(ax2, "on")
set(ax2, FontSize=9)
exportgraphics(fig2, "results/step_response.pdf", ContentType="vector")
exportgraphics(fig2, "results/step_response.png", Resolution=300)

% ---- 図3：ばらつきの中の立ち上がり時間 ----
fig3 = figure(Units="centimeters", Position=[2 2 12 7], Color="w");
histogram(1000*mc.rise, BinWidth=1, FaceColor=blue)
xline(1000*cfg.spec.rise, "--", "要求（以下）", Color=[0.8 0.3 0], ...
    LabelOrientation="horizontal", LabelHorizontalAlignment="left")
xlabel("立ち上がり時間 [ms]")
ylabel("回数")
set(gca, FontSize=9)
exportgraphics(fig3, "results/robustness.pdf", ContentType="vector")
exportgraphics(fig3, "results/robustness.png", Resolution=300)

% ---- 表：モデルの数（決め方つき）と、要求仕様との比較 ----
final = evaluate(chosen, cfg);
paramTable = table(["R"; "K"; "b"; "Tf"; "J"; "L"], [R; K; b; Tf; J2; cfg.L_catalog], ...
    ["Ohm"; "V*s/rad"; "N*m*s/rad"; "N*m"; "kg*m^2"; "H"], ...
    ["拘束試験"; "電圧一定の落ち着いた値"; "polyfit の傾き"; "polyfit の切片"; "惰性試験に fminsearch"; "カタログ"], ...
    VariableNames=["parameter" "value" "unit" "source"]);
items  = ["rise"; "os"; "ts"; "drop"; "rec"];
target = cellfun(@(name) cfg.spec.(name), cellstr(items));
result = cellfun(@(name) final.(name), cellstr(items));
specTable = table(["立ち上がり [s]"; "行き過ぎ [%]"; "整定 [s]"; "落ち込み [%]"; "戻るまで [s]"], target, result, result <= target, ...
    VariableNames=["item" "target" "result" "ok"]);
disp(paramTable)
disp(specTable)
writetable(paramTable,   "results/parameters.csv",   Encoding="UTF-8")
writetable(specTable,    "results/requirements.csv", Encoding="UTF-8")
writetable(designTable,  "results/design.csv",       Encoding="UTF-8")
writetable(lamTable,     "results/lambda.csv",       Encoding="UTF-8")
writetable(mc,           "results/metrics.csv",      Encoding="UTF-8")
writetable(inertiaTable, "results/inertia.csv",      Encoding="UTF-8")
