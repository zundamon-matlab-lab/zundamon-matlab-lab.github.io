function [m, s, se, detail] = spread(x, options)
%SPREAD 1 つの試料の平均・標準偏差・平均の標準誤差・信頼区間
%   [m, s, se] = labtools.spread(x)
%   [m, s, se, detail] = labtools.spread(x, Confidence=0.95)
%     x   1 つの試料の測定値（1 行か 1 列、2 個以上）
%     m   平均、s 標準偏差（n-1 で割る）、se 平均の標準誤差（s/√n）
%     detail  構造体。n（使った個数）・missing（欠けの個数）・
%             halfWidth（区間の片側の幅）・low・high・confidence
%
%   欠けた値（NaN）は、警告を出して除く。行列を渡すとエラーにする
%   （列ごとの平均と全体の個数がまざって、まちがった標準誤差になるため）。
%
%   例：[m, s, se] = labtools.spread([12.1 12.6 11.9 12.4])

%   ずんだもんmatlab研究室 20本目「関数ファイルを作る」（説明用の例）
arguments
    x double {mustBeOneSample}
    options.Confidence (1,1) double {mustBeGreaterThan(options.Confidence, 0), ...
        mustBeLessThan(options.Confidence, 1)} = 0.95
end

lost = isnan(x);
if any(lost)
    warning("labtools:missingValue", "欠けた値を %d 個除きました。", nnz(lost))
    x = x(~lost);
end
n = numel(x);
if n < 2
    error("labtools:tooFewValues", "ばらつきを調べるには 2 個以上の値がいります（%d 個でした）。", n)
end

m  = mean(x);
s  = std(x);
se = s/sqrt(n);

detail.n          = n;
detail.missing    = nnz(lost);
detail.halfWidth  = tValue(options.Confidence, n - 1)*se;   % private の中の関数
detail.low        = m - detail.halfWidth;
detail.high       = m + detail.halfWidth;
detail.confidence = options.Confidence;
end

function mustBeOneSample(x)
if ~isempty(x) && ~isvector(x)
    error("labtools:notOneSample", ...
        "%d×%d の行列です。1 つの試料の値を、1 行か 1 列で渡してください。", size(x, 1), size(x, 2))
end
if any(isinf(x), "all")
    error("labtools:infinite", "無限大（Inf）が入っています。")
end
end
