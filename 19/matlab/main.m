%% 方程式の答えを全部探す・回路の動作点を条件を変えて求める（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」
%
%   1. 区間を刻んで、f(x) = 0 の答えを全部探す（無限大へ飛ぶ所は、答えに入れない）
%   2. 電源・抵抗・ダイオードの回路の動作点を求める
%   3. 電源の電圧・抵抗・温度を変えて、動作点の動き方を調べる
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の式で使うときは、下の「設定」の equations と区間を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定：答えを全部探す式（名前・式・探す区間）
equations = {
    "x^2 - 2",    @(x) x^2 - 2,    [-3 3]
    "(x - 1)^2",  @(x) (x - 1)^2,  [-3 3]
    "tan(x) - x", @(x) tan(x) - x, [0.5 12]
    };

%% 設定：回路
cfg.supply     = 5;             % 電源の電圧 [V]
cfg.resistance = 1000;          % 抵抗 [Ω]
cfg.Is         = 1e-12;         % 逆方向飽和電流 [A]（300 K でのモデルの値）
cfg.Vt         = 0.02585;       % 熱電圧 [V]（300 K）
cfg.supplies    = (1:10)';                  % 変えてみる電源の電圧 [V]
cfg.resistances = logspace(2, 5, 13)';      % 変えてみる抵抗 [Ω]（100 Ω 〜 100 kΩ）
cfg.temperatures = (-20:10:100)';           % 変えてみる温度 [℃]
cfg.resultFolder = "results";

if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end

%% 1. 答えを全部探す
for k = 1:size(equations, 1)
    [roots, jumps] = findAllRoots(equations{k, 2}, equations{k, 3});
    fprintf("\n%s = 0（%g から %g まで）\n", equations{k, 1}, equations{k, 3})
    disp(roots)
    if ~isempty(jumps)
        fprintf("  答えに入れなかった所（飛んでいる）：%s\n", join(compose("%.4f", jumps), "、"))
    end
end

%% 2. 動作点
[V, I] = diodeOperatingPoint(cfg.supply, cfg.resistance, cfg.Is, cfg.Vt);
fprintf("\n動作点：V = %.4f V、I = %.4f mA\n", V, I*1e3)

%% 3. 条件を変える
[V, I] = diodeOperatingPoint(cfg.supplies, cfg.resistance, cfg.Is, cfg.Vt);
bySupply = table(cfg.supplies, V, I*1e3, VariableNames=["supply_V" "V_V" "I_mA"]);

[V, I] = diodeOperatingPoint(cfg.supply, cfg.resistances, cfg.Is, cfg.Vt);
byResistance = table(cfg.resistances, V, I*1e3, VariableNames=["resistance_ohm" "V_V" "I_mA"]);

[Is, Vt] = diodeAtTemperature(cfg.temperatures, Is0=cfg.Is, Vt0=cfg.Vt);
[V, I] = diodeOperatingPoint(cfg.supply, cfg.resistance, Is, Vt);
byTemperature = table(cfg.temperatures, V, I*1e3, Is, VariableNames=["temperature_degC" "V_V" "I_mA" "Is_A"]);

disp(bySupply)
disp(byResistance)
disp(byTemperature)
p = polyfit(cfg.temperatures, V, 1);
fprintf("温度が 1 ℃上がると、ダイオードの電圧は約 %.2f mV 変わります。\n", p(1)*1e3)

%% 4. 残す
writetable(bySupply, fullfile(cfg.resultFolder, "by_supply.csv"))
writetable(byResistance, fullfile(cfg.resultFolder, "by_resistance.csv"))
writetable(byTemperature, fullfile(cfg.resultFolder, "by_temperature.csv"))
fig = plotDiodeStudy(cfg, bySupply, byResistance, byTemperature);
exportgraphics(fig, fullfile(cfg.resultFolder, "diode.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "diode.png"), Resolution=300)
fprintf("%s に表と図を保存しました。\n", cfg.resultFolder)
