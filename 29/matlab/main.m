%% 試料を強い順に並べて、順位がどれくらい確かかも調べる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
%
%   1. 表を読み、名前を run1, run2, …, run10 の順（数の順）に並べる
%   2. 強い順に、行ごと並べて順位を付ける（同じ値は同じ順位、欠けは最後）
%   3. 測り直したら順位が入れかわるかを、平均の標準誤差から乱数でまねる
%   4. 上位の表と図を残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
%         動画の 5 つの試料なら dataFile を fullfile("data", "samples.csv") にする。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
dataFile     = fullfile("data", "strength_tests.csv");   % 1 行が 1 試料の表
nameColumn   = "name";                  % 名前の列
valueColumn  = "strength";              % 並べる列（強さ [MPa]。欠けは空のマス）
valueLabel   = "強さ [MPa]";            % 図の軸に書く言葉
sdColumn     = "sd";                    % くり返し測ったときの標準偏差の列（なければ順位の確かさは飛ばす）
countColumn  = "n";                     % 測った回数の列
thenBy       = "temp";                  % 同じ値のときに、次に見る列（小さい順）
ties         = "min";                   % 同じ値の順位の付け方（"min"・"dense"・"mean"）
topCount     = 5;                       % 上から何個を見せるか
trials       = 10000;                   % 測り直しをまねる回数
resultFolder = "results";               % 結果を入れるフォルダー

%% 1. 読んで、名前の順にそろえる
T = readtable(dataFile, TextType="string", Encoding="UTF-8");
T = T(naturalOrder(T.(nameColumn)), :);
fprintf("%d 個の試料：%s\n", height(T), join(T.(nameColumn), "・"))

%% 2. 強い順に並べて、順位を付ける
R = rankSamples(T, valueColumn, Ties=ties, ThenBy=thenBy);
lost = isnan(R.(valueColumn));
if any(lost)
    fprintf("値が欠けているので、順位を付けないもの：%s\n", join(R.(nameColumn)(lost), "・"))
end

%% 3. 順位の確かさ
se = nan(height(R), 1);
if all(ismember([sdColumn countColumn], string(R.Properties.VariableNames)))
    se = R.(sdColumn)./sqrt(R.(countColumn));
    R = [R rankStability(R.(valueColumn), se, Trials=trials)];
end

%% 4. 上位を見せて、残す
top = R(1:min(topCount, nnz(~lost)), :);
disp(top)
if ismember("pFirst", string(R.Properties.VariableNames))
    fprintf("測り直しを %d 回まねると、%s が 1 位になったのは %.0f%% でした。\n", ...
        trials, R.(nameColumn)(1), 100*R.pFirst(1))
end
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
writetable(R, fullfile(resultFolder, "ranking.csv"), Encoding="UTF-8")
fig = plotRanking(R, valueColumn, se, Label=valueLabel, LabelColumn=nameColumn);
exportgraphics(fig, fullfile(resultFolder, "ranking.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(resultFolder, "ranking.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", resultFolder)
