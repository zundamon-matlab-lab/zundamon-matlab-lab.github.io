function R = summarizeJudge(J, by)
%SUMMARIZEJUDGE judgeTable の結果を、項目ごと（"item"）か試料ごと（"sample"）に数える
%   measured 測った数、passed 合格の数、missing 測っていない数、passRate 合格率
%   low95・high95 は、合格率の 95% 信頼区間（ウィルソンの方法）。
%   8 個中 7 個が合格でも、本当の合格率は 0.88 とは限らない。数が少ないほど、この幅が広くなる。
%   測っていないものは、合格率の計算に入れない。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
arguments
    J table
    by (1,1) string {mustBeMember(by, ["item" "sample"])}
end

names = unique(J.(by), "stable");
n = numel(names);
measured = zeros(n, 1);
passed   = zeros(n, 1);
missing_ = zeros(n, 1);
for k = 1:n
    code = J.code(J.(by) == names(k));
    missing_(k) = nnz(code == "missing");
    measured(k) = numel(code) - missing_(k);
    passed(k)   = nnz(code == "ok");
end

z = sqrt(2)*erfinv(0.95);                   % 正規分布の 95% の幅（およそ 1.96）
p = passed./measured;                       % 1 つも測っていないときは NaN
center = (p + z^2./(2*measured))./(1 + z^2./measured);
half = z./(1 + z^2./measured).*sqrt(p.*(1 - p)./measured + z^2./(4*measured.^2));
R = table(names, measured, passed, missing_, p, max(center - half, 0), min(center + half, 1), ...
    VariableNames=[by "measured" "passed" "missing" "passRate" "low95" "high95"]);
end
