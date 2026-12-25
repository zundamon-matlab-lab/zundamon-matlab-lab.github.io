%% MATLAB の環境を調べて、行列の道具とグラフを試す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」
%
% 動画で紹介した MATLAB の 3 つの特徴を、自分の作業で使える形にしてある。
%   0. 環境        この PC の MATLAB の版・製品と、動画のどの回のコードが動くか
%   1. 何でも行列  2 つの行列で、どの掛け算ができるかを大きさから調べる
%   2. 番号は 1 から  最大・最小・ある数に近い値が、行列の何行目・何列目にあるか
%   3. グラフ      何本もの線を 1 回の計算で作り、論文に貼る大きさで保存する
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の行列で試すときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
A = [1 2; 3 4];                         % 掛け算を調べる行列（動画と同じ）
B = [5 6; 7 8];
M = [1 2 3; 4 5 6; 7 8 9];              % 番号で取り出す行列（動画と同じ）
nearTo = 5.2;                           % この数にいちばん近い値の場所を探す
step   = 0.1;                           % 横軸の刻み [rad]
waves  = [1 2 3];                       % sin(kx) の k
figureWidth  = 85;                      % 図の幅 [mm]
figureHeight = 60;                      % 図の高さ [mm]
resultFolder = "results";               % 結果を入れるフォルダー

%% 0. この PC の環境と、動かせる回
[info, products] = checkEnvironment();
fprintf("MATLAB %s（%s）、入っている製品 %d 個\n", info.release, info.system, height(products))
disp(products)

episodes = checkEpisodes(fullfile("data", "episodes.csv"), products.name);
fprintf("動画のコードが動く回：%d／%d\n", nnz(episodes.ok), height(episodes))
if ~all(episodes.ok)
    disp(episodes(~episodes.ok, ["episode" "title" "status"]))
end

%% 1. 何でも行列：どの掛け算ができるか
fprintf("A は %d×%d、B は %d×%d\n", size(A), size(B))
disp(whichProducts(A, B))
if size(A, 2) == size(B, 1)
    disp("A * B（行列の掛け算）")
    disp(A * B)
end
if isequal(size(A), size(B))
    disp("A .* B（同じ場所どうしの掛け算）")
    disp(A .* B)
end
disp("横 1 列と縦 1 列では、.* がエラーにならず、広がった表になる：")
disp(whichProducts([1 2 3], [1; 2; 3]))

%% 2. 番号は 1 から：値のある場所
fprintf("M(3,2) = %g、M(3,end) = %g\n", M(3, 2), M(3, end))
disp("いちばん大きい値")
disp(locateValue(M, "max"))
fprintf("%g にいちばん近い値\n", nearTo)
disp(locateValue(M, nearTo))

%% 3. グラフがすぐ描ける：何本もの線を 1 回の計算で
x = (0:step:2*pi).';                    % 縦 1 列（63 個）
Y = sin(x * waves);                     % 63×1 と 1×3 の掛け算で、63×3 の表になる
fprintf("x は %d×%d、Y は %d×%d\n", size(x), size(Y))
fig = plotWaves(x, Y, "k = " + waves, WidthMm=figureWidth, HeightMm=figureHeight);

%% 残す
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
exportgraphics(fig, fullfile(resultFolder, "waves.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(resultFolder, "waves.png"), Resolution=300)
writetable(products, fullfile(resultFolder, "products.csv"), Encoding="UTF-8")
writetable(episodes, fullfile(resultFolder, "episodes_check.csv"), Encoding="UTF-8")
fprintf("図と表を %s に保存しました。\n", resultFolder)
