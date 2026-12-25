function P = predictPolynomial(fit, xNew)
%PREDICTPOLYNOMIAL 当てはめた式で値を見積もり、2 種類の区間をつけて表で返す
%   P = predictPolynomial(fit, xNew) の列：
%     x, y               見積もる場所と、式の値
%     lineLow, lineHigh  「式そのもの」がある範囲の見積もり（信頼区間）
%     newLow, newHigh    「次に 1 回測った値」が入る範囲の見積もり（予測区間）
%     outside            測った範囲の外なら true
%   予測区間は、式の見積もりのぶれに、1 回ごとの測定のばらつきも足すので、必ず広い。
%
%   測った範囲の外が 1 つでもあると警告を出す。区間は「式の形が正しいとき」の
%   広さなので、範囲の外で本当の値を含む保証にはならない。
%
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」（説明用の例）
arguments
    fit (1,1) struct
    xNew (:,1) double {mustBeFinite}
end

[y, delta] = polyval(fit.p, xNew, fit.S);    % delta：次の 1 回の測定まで含めた標準誤差
halfNew  = fit.t*delta;
halfLine = fit.t*sqrt(max(delta.^2 - fit.s^2, 0));
outside = xNew < fit.xRange(1) | xNew > fit.xRange(2);
if any(outside)
    warning("predictPolynomial:outside", ...
        "測った範囲（%g〜%g）の外が %d 個あります。外の値は、あてになりません。", ...
        fit.xRange(1), fit.xRange(2), nnz(outside))
end

P = table(xNew, y, y - halfLine, y + halfLine, y - halfNew, y + halfNew, outside, ...
    VariableNames=["x" "y" "lineLow" "lineHigh" "newLow" "newHigh" "outside"]);
end
