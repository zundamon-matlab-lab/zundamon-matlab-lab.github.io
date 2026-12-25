function J = numericJacobian(model, p, x)
%NUMERICJACOBIAN パラメーターを 1 つずつ少し動かしたときの、式の値の変わり方
%   J の i 行 j 列は、x の i 番目での「式の値の増え方 ÷ p(j) の増え方」。
%   前と後ろの両方に動かして引く（中心差分）ので、片側だけより正確。
%
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」（説明用の例）
arguments
    model (1,1) function_handle
    p (1,:) double
    x (:,1) double
end

J = zeros(numel(x), numel(p));
for j = 1:numel(p)
    size1 = abs(p(j));
    if size1 == 0
        size1 = 1;
    end
    step = eps^(1/3)*size1;                   % 小さすぎると計算の丸めが目立つ
    up = p;
    down = p;
    up(j) = p(j) + step;
    down(j) = p(j) - step;
    J(:, j) = (model(up, x) - model(down, x))/(up(j) - down(j));
end
end
