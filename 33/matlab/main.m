%% 時刻つきの記録を、1 分ごとにまとめ、10 秒ごとに抜き出す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」
%
% 動画の floor(t/60) と mod(k, 10) == 0 を、本物の測定器の記録で使える形にしたもの。
%   ・日付つきの時刻（datetime）でも、始めからの秒でもよい。0 時をまたいでもよい
%   ・記録の間隔が少しばらついていても、時刻が小数でも、計算のずれで区切りをまちがえない
%   ・記録のない時間帯は、行を残して NaN にする（0 にしない・詰めない）
%   ・区切りごとに、記録がどれだけそろっているか（coverage）も出す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（説明用の例：約 1 秒おきの温度の記録。23:57 から 0:05 まで、途中に抜けがある）
cfg.file        = "logger.csv";
cfg.timeColumn  = "time";
cfg.valueColumn = "temp";
cfg.timeFormat  = "yyyy-MM-dd HH:mm:ss.SSS";     % 時刻の書き方。始めからの秒の数なら ""
cfg.width       = minutes(1);                    % まとめる幅（seconds(30)・hours(1) なども可）
cfg.origin      = "clock";                       % 区切り："clock"（毎分 0 秒）か "first"（記録の始めから）
cfg.pickEvery   = seconds(10);                   % 抜き出す間隔
cfg.minCoverage = 0.8;                           % 記録がこの割合より少ない区切りは、表で知らせる
cfg.yLabel      = "温度 [℃]";
cfg.tickFormat  = "HH:mm";                       % 図の横軸の時刻の書き方。"" なら MATLAB にまかせる
cfg.resultFolder = "results";

%% 読む（時刻は、文字ではなく datetime か duration にする）
opts = detectImportOptions(cfg.file);
if cfg.timeFormat ~= ""
    opts = setvartype(opts, cfg.timeColumn, "datetime");
    opts = setvaropts(opts, cfg.timeColumn, InputFormat=cfg.timeFormat);
end
T = sortrows(rmmissing(readtable(cfg.file, opts)), cfg.timeColumn);
t = T.(cfg.timeColumn);
if isnumeric(t)
    t = seconds(t);
end
v = T.(cfg.valueColumn);
fprintf("%d 行、始めから終わりまで %s\n", numel(v), formatElapsed(t(end) - t(1), Decimals=1))

%% 記録が飛んでいる所
step = median(diff(t));
jump = find(diff(t) > 5*step);
for k = jump'
    fprintf("  始めから %s の所で、%s のあいだ記録がありません。\n", ...
        formatElapsed(t(k) - t(1)), formatElapsed(t(k+1) - t(k)))
end

%% 1 分ごとにまとめる
S = summarizeByInterval(t, v, cfg.width, Origin=cfg.origin);
disp(S)
thin = S.coverage < cfg.minCoverage;
fprintf("記録が %.0f %% より少ない区切りが、%d 個のうち %d 個あります（表の coverage）。\n", ...
    100*cfg.minCoverage, height(S), nnz(thin))

%% 10 秒ごとに抜き出す（いちばん近い記録を使う）
idx = pickEvery(t, cfg.pickEvery, Origin=cfg.origin);
Q = table(t(idx), v(idx), VariableNames=[cfg.timeColumn cfg.valueColumn]);
fprintf("%s ごとに、%d 個を抜き出しました。\n", formatElapsed(cfg.pickEvery), height(Q))

%% 図と表を残す
fig = figure(Units="centimeters", Position=[2 2 16 9], Color="w");
ax = axes(fig);
hold(ax, "on")
broken = v;
broken(jump) = NaN;                              % 記録が飛んだ所で線を切る
plot(ax, t, broken, "-", Color=[0.7 0.7 0.7], DisplayName="記録した値")
center = S.from + cfg.width/2;
errorbar(ax, center(~thin), S.average(~thin), S.sd(~thin), "o", Color=[0 0.35 0.65], MarkerFaceColor="w", ...
    LineWidth=1.2, DisplayName="区切りごとの平均 ± 標準偏差")
plot(ax, center(thin), S.average(thin), "x", Color=[0.8 0.2 0.1], MarkerSize=9, LineWidth=1.5, ...
    DisplayName="記録が足りない区切りの平均")
if height(S) <= 20                               % 区切りが多いときは、目盛りの場所を MATLAB にまかせる
    xticks(ax, [S.from; S.to(end)])
end
if cfg.tickFormat ~= "" && isdatetime(t)
    xtickformat(ax, cfg.tickFormat)
end
xlabel(ax, "時刻")
ylabel(ax, cfg.yLabel)
legend(ax, Location="southeast", Box="off")
grid(ax, "on")
box(ax, "on")
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
exportgraphics(fig, fullfile(cfg.resultFolder, "intervals.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "intervals.png"), Resolution=300)
writetable(S, fullfile(cfg.resultFolder, "by_interval.csv"))
writetable(Q, fullfile(cfg.resultFolder, "picked.csv"))
fprintf("図と表を %s に保存しました。\n", cfg.resultFolder)
