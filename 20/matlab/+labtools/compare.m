function R = compare(x, y, options)
%COMPARE 2 つの試料の平均の差（y - x）と、その信頼区間
%   R = labtools.compare(x, y)
%   R は構造体。difference（差）・se（差の標準誤差）・df（自由度）・
%   low・high（信頼区間）・includesZero（区間に 0 が入っているか）。
%
%   2 つの試料のばらつきは、違っていてもよい（ウェルチの方法）。
%   includesZero が true なら、このデータだけでは「差がある」とは言い切れない
%   （「差がない」ことを確かめたわけではない）。
%   同じ物を前と後で 2 回測ったデータのように、対になっているときは使わない。
%
%   例：labtools.compare([12.1 12.6 11.9 12.4], [11.0 11.3 10.8 11.1 11.2])

%   ずんだもんmatlab研究室 20本目「関数ファイルを作る」（説明用の例）
arguments
    x double
    y double
    options.Confidence (1,1) double = 0.95
end

[mx, ~, ex, dx] = labtools.spread(x, Confidence=options.Confidence);
[my, ~, ey, dy] = labtools.spread(y, Confidence=options.Confidence);
if ex == 0 && ey == 0
    error("labtools:noSpread", "どちらの試料もばらつきが 0 なので、区間を計算できません。")
end

R.difference = my - mx;
R.se   = hypot(ex, ey);
R.df   = (ex^2 + ey^2)^2/(ex^4/(dx.n - 1) + ey^4/(dy.n - 1));
half   = tValue(options.Confidence, R.df)*R.se;
R.low  = R.difference - half;
R.high = R.difference + half;
R.includesZero = R.low <= 0 && 0 <= R.high;
end
