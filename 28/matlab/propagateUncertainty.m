function r = propagateUncertainty(f, values, stds, options)
%PROPAGATEUNCERTAINTY 測った値のばらつきが、計算の結果にどう伝わるかを求める
%   r = propagateUncertainty(f, values, stds)
%     f       計算の式。例：@(V, I) V./I（引数は測る量の数だけ。点つきの計算で書く）
%     values  測った値。例：[5 0.1]
%     stds    それぞれの標準偏差。例：[0.02 0.001]
%   名前つきの指定：
%     Names=["V" "I"]                   測る量の名前（表に出る）
%     Distribution=["normal" "uniform"] ばらつきの形。仕様が「±a の中のどこか」なら、
%                                       "uniform" にして標準偏差を a/√3 にする
%     Correlation=C                     測る量どうしの相関の行列（なければ互いに関係なし）
%     Samples=100000、Seed=0、Confidence=0.95
%
%   2 つの方法で求めて、答えに入れる。
%     線形の近似      r.value, r.std        … 式を、答えのまわりでまっすぐとみなす
%     モンテカルロ法  r.mcMean, r.mcStd, r.mcLow, r.mcHigh … 乱数で測定をまねる
%   r.linearOk が false なら、2 つが合っていない。式の曲がりが効いているので、
%   mcLow〜mcHigh（真ん中の 95%）を使う。
%
%   r.budget は「どの測定が効いているか」の表。
%     sensitivity  その量が 1 増えたときの、結果の増え方
%     effect       その量だけがばらついたときの、結果の標準偏差
%     share        結果のばらつき（2 乗）のうち、その量の分 [%]
%     stdIfHalved  その量のばらつきを半分にできたときの、結果の標準偏差
%
% ずんだもんmatlab研究室 28本目「誤差の伝わり方を調べる」（説明用の例）
arguments
    f (1,1) function_handle
    values (1,:) double {mustBeFinite, mustBeNonempty}
    stds (1,:) double {mustBeNonnegative, mustBeFinite}
    options.Names (1,:) string = "x" + (1:numel(values))
    options.Distribution (1,:) string {mustBeMember(options.Distribution, ["normal" "uniform"])} = "normal"
    options.Correlation (:,:) double = eye(numel(values))
    options.Samples (1,1) double {mustBeInteger, mustBePositive} = 100000
    options.Seed (1,1) double {mustBeInteger, mustBeNonnegative} = 0
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
end

k = numel(values);
C = options.Correlation;
if numel(stds) ~= k
    error("propagateUncertainty:size", "値が %d 個、標準偏差が %d 個です。数をそろえてください。", k, numel(stds))
end
if ~isequal(size(C), [k k]) || ~issymmetric(C) || any(diag(C) ~= 1) || min(eig(C)) < -1e-10
    error("propagateUncertainty:correlation", "相関の行列は、対角が 1 で左右対称の %d×%d にしてください。", k, k)
end
shape = repmat("normal", 1, k);
shape(:) = options.Distribution;             % 1 つだけ渡したときは、全部に使う
if any(shape == "uniform") && ~isequal(C, eye(k))
    error("propagateUncertainty:uniformCorrelation", "相関を入れるときは、ばらつきを全部 normal にしてください。")
end

checkFormula(f, values)

%% 線形の近似：傾き × 標準偏差 を、相関も入れて 2 乗で足す
value = evaluate(f, values);
sensitivity = zeros(1, k);
for j = 1:k
    step = 1e-3*stds(j);
    if step == 0
        step = eps^(1/3)*max(abs(values(j)), 1);
    end
    up = values;
    down = values;
    up(j) = values(j) + step;
    down(j) = values(j) - step;
    sensitivity(j) = (evaluate(f, up) - evaluate(f, down))/(up(j) - down(j));
end
total = @(s) sqrt(max((sensitivity.*s)*C*(sensitivity.*s)', 0));
r.value = value;
r.std = total(stds);

effect = abs(sensitivity.*stds)';
stdIfHalved = zeros(k, 1);
for j = 1:k
    better = stds;
    better(j) = stds(j)/2;
    stdIfHalved(j) = total(better);
end
r.budget = table(values', stds', sensitivity', effect, 100*effect.^2/r.std^2, stdIfHalved, ...
    VariableNames=["value" "std" "sensitivity" "effect" "share" "stdIfHalved"], RowNames=options.Names);

%% モンテカルロ法：乱数で測定をまねて、同じ計算をくり返す
stream = RandStream("twister", Seed=options.Seed);
z = randn(stream, options.Samples, k);
if ~isequal(C, eye(k))
    [U, D] = eig(C);
    z = z*(U*sqrt(max(D, 0)))';              % 決めた相関をもつ乱数にする
end
for j = find(shape == "uniform")
    z(:, j) = sqrt(3)*(2*rand(stream, options.Samples, 1) - 1);   % 平均 0・標準偏差 1 の一様な乱数
end
samples = sort(evaluate(f, values + stds.*z));
if any(~isfinite(samples))
    error("propagateUncertainty:notFinite", "計算できない値（0 での割り算など）が出ました。ばらつきの入れ方を見直してください。")
end
tail = (1 - options.Confidence)/2;
limits = interp1(linspace(0, 1, options.Samples), samples, [tail, 1 - tail]);
r.mcMean = mean(samples);
r.mcStd = std(samples);
r.mcLow = limits(1);
r.mcHigh = limits(2);
r.confidence = options.Confidence;
% 目安：標準偏差のちがいが 2% 以内、平均のずれが標準偏差の 5% 以内
r.linearOk = abs(r.mcStd - r.std) <= 0.02*r.std && abs(r.mcMean - r.value) <= 0.05*r.std;
r.samples = samples;
end

function y = evaluate(f, X)
% X の 1 列目を 1 番目の引数、2 列目を 2 番目の引数……として式を計算する
inputs = num2cell(X, 1);
y = f(inputs{:});
end

function checkFormula(f, values)
% 測定 3 回ぶんを渡して、答えも 3 つになるかを先に確かめる（点の付け忘れを見つける）
advice = "引数の数と、.* ./ .^ の点を確かめてください。";
try
    y = evaluate(f, repmat(values, 3, 1));
catch err
    error("propagateUncertainty:formula", "式を計算できません（%s）。%s", err.message, advice)
end
if ~isequal(size(y), [3 1])
    error("propagateUncertainty:formula", "3 回ぶんの値を渡すと、答えが %d×%d になりました。%s", ...
        size(y, 1), size(y, 2), advice)
end
end
