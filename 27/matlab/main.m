%% 式・測ったデータ・2 つの変数の積分を、確かめながら計算する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 27本目「式を integral で積分する」
%
%   1. 抵抗で熱になるエネルギーと、95% に届く時刻を、時定数を変えてくらべる
%   2. 同じ量を「測ったデータ」から計算したときの、ずれのめやすを出す
%   3. 2 つの変数の積分（丸い窓を通る光の割合）
%   4. とても細い山を、integral が見のがす例と、その見つけ方
%   5. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の式で使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.R        = 10;                     % 抵抗 [Ω]
cfg.I0       = 2;                      % はじめの電流 [A]
cfg.taus     = [0.25 0.5 1];           % くらべる電流の時定数 [s]
cfg.fraction = 0.95;                   % 全部の何割に届く時刻を調べるか
cfg.spacings = [0.2 0.1 0.05 0.02 0.01];   % 測る間隔 [s]（2 で使う。時定数は 0.5 秒）
cfg.sigma    = 0.1;                    % 電力の 1 点ごとのばらつき（標準偏差）[W]
cfg.beam     = 1;                      % 光の太さ（中心の約 13.5% になる半径）[mm]
cfg.window   = [0.5 1 1.5];            % 丸い窓の半径 [mm]
cfg.resultFolder = "results";

power = @(t, tau) cfg.R*(cfg.I0*exp(-t/tau)).^2;   % 電力 [W]

%% 1. エネルギーと、95% に届く時刻
for k = numel(cfg.taus):-1:1
    tau = cfg.taus(k);
    p = @(t) power(t, tau);
    c.tau = tau;
    [c.t95, c.total] = timeToFraction(p, cfg.fraction, Scale=tau);
    c.time = linspace(0, 2, 101);
    c.energy = arrayfun(@(te) integral(p, 0, te), c.time);
    curves(k) = c;
end
byTau = table([curves.tau]', [curves.total]', [curves.t95]', cfg.R*cfg.I0^2*[curves.tau]'/2, ...
    -[curves.tau]'/2*log(1 - cfg.fraction), ...
    VariableNames=["tau_s" "energy_J" "t95_s" "energyByHand_J" "t95ByHand_s"]);
disp(byTau)
fprintf("0〜1 秒のエネルギー（時定数 0.5 秒）：%.4f J\n\n", integrateChecked(@(t) power(t, 0.5), 0, 1))

%% 2. 測ったデータから（0〜2 秒を、決まった間隔で測ったとき）
exact = integrateChecked(@(t) power(t, 0.5), 0, 2);
for k = numel(cfg.spacings):-1:1
    t = (0:cfg.spacings(k):2)';
    r = integrateSamples(t, power(t, 0.5), Sigma=cfg.sigma);
    rows(k, :) = [cfg.spacings(k) r.value r.value-exact r.gridError r.refined-exact r.noiseError];
end
spacing = array2table(rows, VariableNames= ...
    ["dt" "trapz_J" "actualError" "gridError" "refinedError" "noiseError"]);
disp(spacing)

%% 3. 2 つの変数の積分：丸い窓を通る光の割合
w = cfg.beam;
light = @(x, y) 2/(pi*w^2)*exp(-2*(x.^2 + y.^2)/w^2);   % 全体で 1 になる明るさ
passed = zeros(numel(cfg.window), 1);
for k = 1:numel(cfg.window)
    a = cfg.window(k);
    passed(k) = integrateRegion(light, [-a a], @(x) -sqrt(a^2 - x.^2), @(x) sqrt(a^2 - x.^2));
end
byWindow = table(cfg.window', passed, 1 - exp(-2*cfg.window'.^2/w^2), ...
    VariableNames=["window_mm" "passed" "byHand"]);
disp(byWindow)

%% 4. とても細い山（3.3 秒のまわり、幅 0.001 秒くらい）
pulse = @(t) exp(-((t - 3.3)/0.001).^2);
[Q, report] = integrateChecked(pulse, 0, 10);     % 答えが合わないという警告が出る
fprintf("細い山：1 回で計算 %.4g、区切って計算 %.6g、手で計算 %.6g\n", report.whole, Q, 0.001*sqrt(pi))

%% 5. 残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(byTau, fullfile(cfg.resultFolder, "energy.csv"))
writetable(spacing, fullfile(cfg.resultFolder, "spacing.csv"))
writetable(byWindow, fullfile(cfg.resultFolder, "window.csv"))
fig = plotEnergy(curves, spacing);
exportgraphics(fig, fullfile(cfg.resultFolder, "energy.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "energy.png"), Resolution=300)
fprintf("%s に保存しました。\n", cfg.resultFolder)
