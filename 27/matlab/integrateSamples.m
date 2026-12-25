function r = integrateSamples(t, y, options)
%INTEGRATESAMPLES 測ったデータを積分し、答えのずれのめやすも出す
%   r = integrateSamples(t, y) の r は構造体：
%     value       台形の面積を足した答え（trapz）
%     refined     点を 1 つおきにした答えと組み合わせて、ずれを小さくした答え
%     gridError   測る間隔が粗いことによる、value のずれのめやす
%     noiseError  y のばらつきによる、value のばらつき（標準偏差）。Sigma を渡したときだけ
%
%   integrateSamples(t, y, Sigma=0.1) の Sigma は、y の 1 点ごとの標準偏差。
%
%   台形の方法のずれは、間隔を半分にすると約 1/4 になる。だから
%   「点を 1 つおきにした答えとの差」の 1/3 が、全部の点を使った答えのずれのめやす。
%   間隔がほぼ同じで、なめらかに変わるデータのときに使える。
%
% ずんだもんmatlab研究室 27本目「式を integral で積分する」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    options.Sigma (1,1) double = NaN
end

n = numel(t);
if numel(y) ~= n || n < 5 || any(diff(t) <= 0)
    error("integrateSamples:badData", "t と y を同じ数（5 個以上）にして、t の小さい順に並べます。")
end

r.value = trapz(t, y);
m = n - mod(n + 1, 2);                    % 1 つおきに使えるように、奇数個の所まで
fine   = trapz(t(1:m), y(1:m));
coarse = trapz(t(1:2:m), y(1:2:m));
r.refined   = r.value + (fine - coarse)/3;
r.gridError = abs(fine - coarse)/3;

weight = ([diff(t); 0] + [0; diff(t)])/2; % 台形の合計は、weight と y をかけて足したものと同じ
r.noiseError = options.Sigma*norm(weight);
end
