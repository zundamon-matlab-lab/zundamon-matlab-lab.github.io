%% 小数の計算のずれを、くらべ方・探し方・計算のしかたで防ぐ（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」
%
%   1. == と、許す幅つきの isClose をくらべる。表せる数で何個ぶん離れているかも出す
%   2. 時刻の並びから、目当ての時刻を確実に探す（findTime）
%   3. 引き算でけたが消える「桁落ち」を見つけて、書きかえた式とくらべる
%   4. 0.1 を 100 万回足したときのずれを、4 つの足し方でくらべる
%   5. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         isClose・findTime・compensatedSum などは、自分のフォルダーに写してそのまま使える。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.relTol       = 1e-9;                     % 割合の幅
cfg.repeat       = 1e6;                      % 0.1 を足す回数
cfg.resultFolder = "results";

%% == と isClose
item = ["0.1 + 0.2 と 0.3"; "3 * 0.1 と 0.3"; "sqrt(2)^2 と 2"; "1e16 + 1 と 1e16"; "0.3001 と 0.3"];
a = [0.1 + 0.2; 3*0.1; sqrt(2)^2; 1e16 + 1; 0.3001];
b = [0.3; 0.3; 2; 1e16; 0.3];
equal = a == b;
near = isClose(a, b, RelTol=cfg.relTol);
steps = ulpDistance(a, b);
difference = a - b;
A = table(difference, steps, equal, near, RowNames=item);
fprintf("equal は ==、near は isClose、steps は表せる数で何個ぶん離れているか\n")
disp(A)

%% 時刻の並びから探す
t = 0:0.1:1;
fprintf("find(t == 0.3) は %d 個。findTime(t, [0.3 0.6 0.7]) は %s 番目\n\n", ...
    nnz(t == 0.3), join(string(findTime(t, [0.3 0.6 0.7])), "・"))

%% 桁落ち：1 - cos(x)
x = 10.^(0:-2:-8)';
direct = 1 - cos(x);
rewritten = 2*sin(x/2).^2;
relativeError = abs(direct - rewritten)./rewritten;
lostDigits = log10(1./rewritten);            % 1 と cos(x) の引き算で、上から何けた消えるか
B = table(x, direct, rewritten, relativeError, lostDigits);
fprintf("1 - cos(x) と、書きかえた 2*sin(x/2)^2（double はおよそ 16 けた）\n")
disp(B)

%% 桁落ち：2 次方程式 x^2 + 1e8 x + 1 = 0
p = [1 1e8 1];
formula = (-p(2) + sqrt(p(2)^2 - 4*p(1)*p(3)))/(2*p(1));
root = stableQuadratic(p(1), p(2), p(3));
fprintf("0 に近い方の解：公式どおり %.6e、stableQuadratic %.6e\n\n", formula, root(2))

%% 0.1 を何度も足す
n = cfg.repeat;
values = repmat(0.1, n, 1);
running = 0;
for k = 1:n
    running = running + values(k);
end
total = [running; sum(values); compensatedSum(values); n*0.1];
error1 = total - n/10;
C = table(total, error1, RowNames=["for で足す"; "sum"; "compensatedSum"; "かけ算 n*0.1"], ...
    VariableNames=["total" "error"]);
fprintf("0.1 を %g 回足した答え（正しい答えは %g）\n", n, n/10)
disp(C)

%% 表と図を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(A, fullfile(cfg.resultFolder, "compare.csv"), WriteRowNames=true, Encoding="UTF-8")
writetable(B, fullfile(cfg.resultFolder, "cancellation.csv"))
writetable(C, fullfile(cfg.resultFolder, "sum.csv"), WriteRowNames=true, Encoding="UTF-8")
xx = logspace(-9, 0, 400)';
cancelError = abs(1 - cos(xx) - 2*sin(xx/2).^2)./(2*sin(xx/2).^2);
count = round(logspace(1, log10(n), 40))';
partial = cumsum(values);
sumError = zeros(numel(count), 2);
for k = 1:numel(count)
    sumError(k, 1) = abs(partial(count(k)) - count(k)/10);
    sumError(k, 2) = abs(compensatedSum(values(1:count(k))) - count(k)/10);
end
fig = plotRounding(xx, cancelError, count, sumError);
exportgraphics(fig, fullfile(cfg.resultFolder, "rounding.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "rounding.png"), Resolution=300)
fprintf("表と図を %s に保存しました。\n", cfg.resultFolder)
