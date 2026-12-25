%% 分圧の抵抗を選び、RC 回路の反応を計算して、時定数を測る（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 39本目「分圧とRC回路」
%
%   1. 動画の分圧を、入力抵抗・抵抗のばらつき・電流まで入れて調べ直す
%   2. 売っている抵抗の全部の組から、条件を満たすものを選ぶ
%   3. RC 回路に方形波を入れたときの電圧を、くり返しが落ち着いた所まで計算する
%   4. 測ったデータから、時定数と 95% 信頼区間を求める
%   5. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の回路で使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
spec.vin        = 5;                   % ふだんの入力の、いちばん大きい電圧 [V]
spec.vinMax     = 5.5;                 % まちがって出るかもしれない、最大の電圧 [V]
spec.limit      = 3.3;                 % 記録する装置に入れてよい電圧の上限 [V]
spec.loadR      = 1e6;                 % 記録する装置の入力抵抗 [Ω]
spec.tolerance  = 0.05;                % 抵抗のばらつき（±5% は 0.05）
spec.maxCurrent = 1e-3;                % センサーから流してよい電流 [A]
spec.maxDrop    = 0.01;                % 装置をつないで下がってよい割合
cfg.series  = "E24";                   % 抵抗の系列（"E12"・"E24"・"E96"）
cfg.range   = [1e3 1e6];               % 使う抵抗の範囲 [Ω]

cfg.R = 10e3;                          % RC 回路の抵抗 [Ω]
cfg.C = 10e-6;                         % コンデンサ [F]
cfg.periods = [1 0.2 0.02];            % 入れる方形波の周期 [s]
cfg.high    = 5;                       % 方形波の高いほうの電圧 [V]
cfg.data    = fullfile("data", "rc_meas.csv");
cfg.resultFolder = "results";

%% 1・2. 分圧
disp("動画の 12 kΩ と 20 kΩ を、同じ条件で調べた結果")
disp(evaluateDivider(12e3, 20e3, spec))
choices = chooseDivider(spec, Series=cfg.series, Range=cfg.range);
disp("条件を全部満たす組（出力の大きい順）")
disp(choices)

%% 3. RC 回路に方形波を入れる
tau = cfg.R*cfg.C;
fprintf("時定数 %.4g 秒、折れ点周波数 %.4f Hz\n", tau, 1/(2*pi*tau))
for k = numel(cfg.periods):-1:1
    T = cfg.periods(k);
    h = T/200;                                             % 1 周期を 200 に分ける
    cycles = ceil(15*tau/T) + 1;                           % 時定数の 15 倍たって、落ち着いてから見る
    t = (0:200*cycles)'*h;
    u = cfg.high*(mod((0:200*cycles)', 200) < 100);        % 前の半分が高い、後ろの半分が 0
    v = rcResponse(t, u, cfg.R, cfg.C, Hold="previous");
    last = numel(t)-200:numel(t);                          % 最後の 1 周期
    waves(k) = struct("period", T, "time", t(last) - t(last(1)), "voltage", v(last));
    ripple(k, :) = [T min(v(last)) max(v(last)) max(v(last))-min(v(last))];
end
ripple = array2table(ripple, VariableNames=["period_s" "min_V" "max_V" "width_V"]);
disp(ripple)

%% 4. 測ったデータから時定数を求める
D = readtable(cfg.data);
D.Properties.VariableNames = ["time_s" "voltage_V"];
fitted = fitTimeConstant(D.time_s, D.voltage_V);
fprintf("時定数 %.5f 秒（95%% 信頼区間 %.5f〜%.5f 秒）、落ち着く電圧 %.4f V、ばらつき %.4f V\n", ...
    fitted.tau, fitted.tauInterval, fitted.final, fitted.rmse)
fprintf("抵抗が %g Ω なら、コンデンサは %.3g μF\n", cfg.R, fitted.tau/cfg.R*1e6)

%% 5. 残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(choices, fullfile(cfg.resultFolder, "divider.csv"))
writetable(ripple, fullfile(cfg.resultFolder, "square_wave.csv"))
writetable(table(fitted.tau, fitted.tauError, fitted.tauInterval(1), fitted.tauInterval(2), fitted.final, fitted.rmse, ...
    VariableNames=["tau_s" "tauError_s" "tauLow_s" "tauHigh_s" "final_V" "rmse_V"]), ...
    fullfile(cfg.resultFolder, "time_constant.csv"))
fig = plotDividerStudy(choices, spec, waves, D, fitted);
exportgraphics(fig, fullfile(cfg.resultFolder, "divider_rc.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "divider_rc.png"), Resolution=300)
fprintf("%s に保存しました。\n", cfg.resultFolder)
