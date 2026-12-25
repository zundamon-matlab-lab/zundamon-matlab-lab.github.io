function C = compareModels(fits, names)
%COMPAREMODELS いくつかの式の当てはまりを、よい順に並べる
%   C = compareModels({fit1, fit2}, ["式1" "式2"]) の列：
%     nParam     パラメーターの数
%     s          残差の標準偏差
%     maxAbs     いちばん大きい残差
%     aicc       小さいほどよい。式を複雑にした分だけ損をするように数えた目安（AICc）
%     deltaAicc  いちばんよい式との差。2 より小さければ、ほとんど差はないと見ることが多い
%   同じデータに当てはめたものどうしだけを比べられる。
%
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」（説明用の例）
arguments
    fits (1,:) cell {mustBeNonempty}
    names (1,:) string
end

fits = [fits{:}];
if any([fits.n] ~= fits(1).n)
    error("compareModels:differentData", "点の数が違うデータの結果は比べられません。")
end
nParam = arrayfun(@(f) numel(f.p), fits)';
s = [fits.s]';
maxAbs = arrayfun(@(f) max(abs(f.residual)), fits)';
aicc = [fits.aicc]';
deltaAicc = aicc - min(aicc);
C = sortrows(table(nParam, s, maxAbs, aicc, deltaAicc, RowNames=names), "aicc");
end
