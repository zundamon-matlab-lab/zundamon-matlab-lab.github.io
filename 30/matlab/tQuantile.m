function t = tQuantile(confidence, df)
%TQUANTILE 自由度 df の t 分布で、-t から t までに confidence の割合が入る t
%   tQuantile(0.95, 2) は 4.3027、自由度が大きくなると 1.96 に近づく。
%   Statistics and Machine Learning Toolbox があれば tinv((1+confidence)/2, df) と同じ。
%   ここでは、基本の MATLAB にある betaincinv（不完全ベータ関数の逆）で計算する。
%
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」（説明用の例）
arguments
    confidence (1,1) double {mustBePositive, mustBeLessThan(confidence, 1)}
    df double {mustBePositive}
end
z = betaincinv(1 - confidence, df/2, 0.5);
t = sqrt(df.*(1 - z)./z);
end
