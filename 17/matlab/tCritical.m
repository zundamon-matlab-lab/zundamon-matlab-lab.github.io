function t = tCritical(confidence, df)
%TCRITICAL t 分布で、真ん中に confidence の割合が入る幅（両側）
%   t = tCritical(0.95, 19) は 2.0930。教科書の「t 分布表」の数と同じ。
%   平均の信頼区間は「平均 ± t × 標準誤差」、自由度 df は「回数 − 1」。
%
%   Statistics and Machine Learning Toolbox があれば tinv((1 + confidence)/2, df) と同じ。
%   ここでは基本の MATLAB にある betaincinv だけで求める。
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
arguments
    confidence (1,1) double {mustBePositive, mustBeLessThan(confidence, 1)}
    df double {mustBePositive, mustBeFinite}
end

b = betaincinv(confidence, 1/2, df/2);
t = sqrt(df.*b./(1 - b));
end
