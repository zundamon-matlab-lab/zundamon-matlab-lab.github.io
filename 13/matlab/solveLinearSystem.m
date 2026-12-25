function [x, info] = solveLinearSystem(A, b)
%SOLVELINEARSYSTEM A\b で解き、その答えを使ってよいかの手がかりも返す
%   [x, info] = solveLinearSystem(A, b)
%     A は係数（式 1 本につき 1 行）、b は右側の数（式と同じ順に縦に並べる）。
%     b を何列にもすると、列ごとに別の条件として、まとめて解く。
%
%   info は構造体：
%     type             "exact"（式と未知数が同じ数）か "leastSquares"（式の方が多い）
%     residual         A*x - b（答えを式に戻したときのずれ）
%     relativeResidual ずれの大きさを、A・x・b の大きさで割ったもの
%     conditionNumber  条件数。b が 0.1% ずれると、x は最大で「条件数 × 0.1%」ずれうる
%
%   答えを 1 つに決められないときは、数を返さずにエラーにする（理由つき）。
%
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」（説明用の例）
arguments
    A (:,:) double {mustBeNonempty, mustBeFinite}
    b (:,:) double {mustBeNonempty, mustBeFinite}
end

[nEq, nVar] = size(A);
if size(b, 1) ~= nEq
    error("solveLinearSystem:sizeMismatch", ...
        "式は %d 本（A の行）ですが、b は %d 行です。b は式と同じ順に、縦に並べます。", nEq, size(b, 1))
end

r = rank(A);                              % 中身のちがう式が何本あるか
if r < nVar
    if nEq <= nVar && rank([A b]) > r
        error("solveLinearSystem:noSolution", "式どうしが矛盾していて、全部を満たす答えがありません。")
    end
    error("solveLinearSystem:manySolutions", ...
        "答えを 1 つに決められません（求める数は %d 個、中身のちがう式は %d 本）。同じ式や、足りない式がないかを見直します。", nVar, r)
end

x = A\b;

if nEq == nVar
    info.type = "exact";
else
    info.type = "leastSquares";           % 残差の 2 乗の合計がいちばん小さい答え
end
info.residual         = A*x - b;
info.relativeResidual = norm(info.residual)/(norm(A)*norm(x) + norm(b));
info.conditionNumber  = cond(A);
if info.conditionNumber > 1e12
    warning("solveLinearSystem:illConditioned", ...
        "条件数が %.1e です。入力の小さなずれで、答えが大きく変わります。", info.conditionNumber)
end
end
