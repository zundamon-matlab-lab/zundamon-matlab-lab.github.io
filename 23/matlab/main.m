%% 校正表で、センサーの電圧を温度に直す。確からしさも付ける（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」
%
%   1. 校正表（data/calibration.csv）を読み、使える形か（向きが変わらないか）を確かめる
%   2. つなぎ方（linear・pchip・spline）のちがいを、点を 1 つずつ隠して見積もる
%   3. 測った電圧（data/measured.csv）を温度に直す。表の外は NaN にして印を付ける
%   4. 電圧のばらつきと校正表の確からしさから、温度の標準偏差を見積もる
%   5. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のセンサーで使うときは、data の 2 つの CSV と、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.tableFile    = fullfile("data", "calibration.csv");
cfg.measuredFile = fullfile("data", "measured.csv");
cfg.signal       = "voltage";                % 信号の列の名前（2 つの CSV で同じ）
cfg.value        = "temperature";            % 値の列の名前（校正表の方だけにある）
cfg.signalText   = "電圧 [mV]";
cfg.valueText    = "温度 [℃]";
cfg.method       = "linear";                 % つなぎ方："linear" "pchip" "spline"
cfg.signalStd    = 0.005;                    % 電圧を 1 回読むときの標準偏差 [mV]（説明用の仮の値）
cfg.valueStd     = 0.1;                      % 校正表の温度の標準偏差 [℃]（説明用の仮の値）
cfg.resultFolder = "results";

%% 校正表を読んで、道具にする
K = readtable(cfg.tableFile);
cal = Calibration(K.(cfg.signal), K.(cfg.value), Method=cfg.method, ...
    SignalStd=cfg.signalStd, ValueStd=cfg.valueStd);
fprintf("校正表：%d 点（%s は %g〜%g）\n\n", numel(cal.Signal), cfg.signalText, cal.Signal(1), cal.Signal(end))

%% つなぎ方のちがい
C = compareMethods(cal.Signal, cal.Value);
fprintf("点を 1 つずつ隠して当てたときのずれ（%s）\n", cfg.valueText)
disp(C)

%% 測った信号を値に直す
M = readtable(cfg.measuredFile);
signal = M.(cfg.signal);
[value, valueStd, inside] = cal.read(signal);
R = table(signal, value, valueStd, inside, VariableNames=[cfg.signal cfg.value "std" "inside"]);
fprintf("読みかえた結果（inside が false の行は、校正表の外）\n")
disp(R)

%% 逆向き：ある温度のとき、何 mV になるはずか
fprintf("25 ℃ のとき %.4f mV\n", cal.signalFor(25))

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(R, fullfile(cfg.resultFolder, "readings.csv"))
writetable(C, fullfile(cfg.resultFolder, "methods.csv"), WriteRowNames=true)
fig = plotCalibration(cal, signal, cfg.signalText, cfg.valueText);
exportgraphics(fig, fullfile(cfg.resultFolder, "calibration.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "calibration.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
