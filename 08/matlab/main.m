%% 冷め方のデータをまとめて処理する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」
%
% data フォルダーの CSV を全部読み、次のことをする。
%   1. データの形を確かめる（列の名前・欠け・時刻の重なり・並び順）
%   2. しきい値まで冷めた時刻を、記録の間も直線でつないで求める
%   3. 冷め方の式 T(t) = Tr + (T0 - Tr) exp(-t/tau) を当てはめる
%   4. 表（CSV と Excel）・図（PDF と PNG）・使った設定を results に残す
% 読めないファイルがあっても止まらず、理由を表に残して次へ進む。
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.dataFolder    = "data";      % CSV を入れたフォルダー
cfg.filePattern   = "*.csv";     % 読むファイルの名前
cfg.expectedFiles = 4;           % あるはずのファイルの数（確かめないときは NaN）
cfg.timeColumn    = "time";      % 時間の列の名前 [分]
cfg.valueColumn   = "temp";      % 温度の列の名前 [℃]
cfg.threshold     = 60;          % 何℃まで冷めた時刻を調べるか
cfg.roomTemp      = 25;          % 室温 [℃]（説明用の仮の値。自分で測った値を入れる）
cfg.resultFolder  = "results";   % 結果を入れるフォルダー

%% ファイルの一覧
files = dir(fullfile(cfg.dataFolder, cfg.filePattern));
files = files(~[files.isdir]);
n = numel(files);
if n == 0
    error("main:noFiles", "%s に %s が見つかりません。現在のフォルダーを確かめてください。", ...
        cfg.dataFolder, cfg.filePattern)
end
if ~isnan(cfg.expectedFiles) && n ~= cfg.expectedFiles
    warning("main:fileCount", "ファイルは %d 個あるはずですが、%d 個でした。", cfg.expectedFiles, n)
end

%% 1つずつ読んで計算する
name      = strings(n, 1);
nPoints   = zeros(n, 1);
lastTemp  = nan(n, 1);
tRecord   = nan(n, 1);
tInterp   = nan(n, 1);
tau       = nan(n, 1);
rmse      = nan(n, 1);
status    = strings(n, 1);
curves    = cell(n, 1);

for k = 1:n
    [~, name(k)] = fileparts(files(k).name);
    try
        D = readCoolingFile(fullfile(files(k).folder, files(k).name), ...
            TimeColumn=cfg.timeColumn, ValueColumn=cfg.valueColumn);
        [tRecord(k), tInterp(k)] = timeToReach(D.time, D.temp, cfg.threshold);
        fitted      = fitCooling(D.time, D.temp, cfg.roomTemp);
        nPoints(k)  = height(D);
        lastTemp(k) = D.temp(end);
        tau(k)      = fitted.tau;
        rmse(k)     = fitted.rmse;
        curves{k}   = struct("name", name(k), "data", D, "fit", fitted);
        status(k)   = "OK";
    catch err
        status(k) = "読めない：" + err.message;
        warning("main:skipped", "%s を飛ばしました（%s）", files(k).name, err.message)
    end
end

%% 表にまとめる
R = table(name, nPoints, lastTemp, tRecord, tInterp, tau, rmse, status, ...
    VariableNames=["name" "nPoints" "lastTemp_degC" "tRecord_min" "tInterp_min" ...
                   "tau_min" "rmse_degC" "status"]);
R = sortrows(R, "tau_min");      % 冷めやすい順（計算できなかったものは最後）
disp(R)

%% 図・表・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(R, fullfile(cfg.resultFolder, "summary.csv"), Encoding="UTF-8")
writetable(R, fullfile(cfg.resultFolder, "summary.xlsx"))
good = ~cellfun(@isempty, curves);
if any(good)
    fig = plotCooling([curves{good}], cfg.threshold);
    exportgraphics(fig, fullfile(cfg.resultFolder, "cooling.pdf"), ContentType="vector")
    exportgraphics(fig, fullfile(cfg.resultFolder, "cooling.png"), Resolution=300)
end
saveRunInfo(fullfile(cfg.resultFolder, "run_info.json"), cfg, files)
fprintf("%d 個のうち %d 個を計算し、%s に保存しました。\n", n, nnz(good), cfg.resultFolder)
