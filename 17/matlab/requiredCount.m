function n = requiredCount(s, halfWidth, confidence)
%REQUIREDCOUNT 平均の信頼区間を ± halfWidth 以下にするには、何回測ればよいか
%   n = requiredCount(0.015, 0.005) は、標準偏差 0.015 の測定で、
%   平均の 95% 信頼区間を ±0.005 以下にする回数の見積もり。halfWidth は並びでもよい。
%
%   s は予備の測定（先に少しだけ測ったもの）の標準偏差。s そのものもぶれるので、
%   答えは目安。測定器のずれ（いつも高めに出るなど）は、回数を増やしても減らない。
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
arguments
    s (1,1) double {mustBePositive, mustBeFinite}
    halfWidth double {mustBePositive, mustBeFinite}
    confidence (1,1) double {mustBePositive, mustBeLessThan(confidence, 1)} = 0.95
end

z = sqrt(2)*erfinv(confidence);              % 回数がとても多いときの t の値（95% なら 1.96）
n = max(2, floor((z*s./halfWidth).^2));      % 少なめの見積もりから始めて、足りるまで増やす
for k = 1:numel(n)
    while tCritical(confidence, n(k) - 1)*s/sqrt(n(k)) > halfWidth(k)
        n(k) = n(k) + 1;
    end
end
end
