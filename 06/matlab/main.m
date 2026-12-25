%% しきい値を下回っていた「区間」を全部探して、表と図にする（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 6本目「条件でデータを探す」
%
% 動画の find(T.temp <= 60, 1) は「最初に 60 以下を記録したのは何番目か」を調べる。
% ここではそれを広げて、しきい値を下回っていた区間を全部、始まり・終わり・長さ・最小値の表にする。
%   ・始まりと終わりは、記録の間を直線でつないで求める
%   ・しきい値の近くで細かく行き来した分は、戻り幅を使って 1 つの区間にまとめる
%   ・短すぎる区間（1 点だけの飛びなど）は数えない
%   ・もとの表の行に、何番目の区間かの番号を付けて、あとから取り出せるようにする
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（説明用の例：恒温槽の温度が、下限の 38 ℃ を下回った区間）
cfg.file        = "bath.csv";
cfg.timeColumn  = "time";        % 時間の列 [分]
cfg.valueColumn = "temp";        % 値の列 [℃]
cfg.level       = 38;            % しきい値
cfg.side        = "below";       % 下回った区間は "below"、上回った区間は "above"
cfg.hysteresis  = 0.5;           % 戻り幅：38.5 ℃ をこえるまでは、続いているとみなす
cfg.minDuration = 1;             % 1 分より短い区間は数えない
cfg.xLabel      = "時間 [分]";
cfg.yLabel      = "温度 [℃]";
cfg.resultFolder = "results";

%% 読む（数でない行があれば、知らせて除く）
T = readtable(cfg.file, VariableNamingRule="preserve");
D = T(:, [cfg.timeColumn cfg.valueColumn]);
bad = any(ismissing(D), 2);
if any(bad)
    warning("main:missing", "欠けている %d 行を除きました。", nnz(bad))
    D(bad, :) = [];
end
t = D.(cfg.timeColumn);
y = D.(cfg.valueColumn);

%% 戻り幅と最短の長さで、見つかる数がどう変わるか
raw    = findEvents(t, y, cfg.level, Side=cfg.side);
merged = findEvents(t, y, cfg.level, Side=cfg.side, Hysteresis=cfg.hysteresis);
E      = findEvents(t, y, cfg.level, Side=cfg.side, Hysteresis=cfg.hysteresis, ...
    MinDuration=cfg.minDuration);
fprintf("しきい値だけ：%d 区間 → 戻り幅 %g：%d 区間 → %g 分より短いものを除く：%d 区間\n", ...
    height(raw), cfg.hysteresis, height(merged), cfg.minDuration, height(E))
disp(E)

%% まとめ（論理値の平均は、条件に合う割合になる）
total = sum(E.duration);
fprintf("区間の合計 %.1f 分（記録した %.0f 分の %.1f %%）\n", total, t(end) - t(1), 100*total/(t(end) - t(1)))
if cfg.side == "below"
    hit = y <= cfg.level;
else
    hit = y >= cfg.level;
end
fprintf("条件に合う点は %d 個のうち %d 個（%.1f %%）\n", numel(y), nnz(hit), 100*mean(hit))
if any(E.cutAtStart | E.cutAtEnd)
    disp("cutAtStart か cutAtEnd が 1 の区間は、記録の端で切れています。本当の長さはもっと長いかもしれません。")
end

%% 図・表を残す
fig = plotEvents(t, y, cfg.level, E, XLabel=cfg.xLabel, YLabel=cfg.yLabel);
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
exportgraphics(fig, fullfile(cfg.resultFolder, "events.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "events.png"), Resolution=300)
writetable(E, fullfile(cfg.resultFolder, "events.csv"))
D.event = eventNumber(t, E);     % 行ごとの区間の番号（どの区間でもない行は 0）
writetable(D, fullfile(cfg.resultFolder, "data_with_event.csv"))
fprintf("図と表を %s に保存しました。1 つ目の区間の行は D(D.event == 1, :) で取り出せます。\n", cfg.resultFolder)
