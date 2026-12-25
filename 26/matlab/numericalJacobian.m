function J = numericalJacobian(f, x)
%NUMERICALJACOBIAN f の傾きを、少しずらした値との差で求める（中心差分）
%   J(i, j) は、「j 番目の未知数を少し動かしたとき、i 番目の式の値がどれだけ変わるか」。
%   未知数が 1 つなら、ふつうの微分と同じ。
%
%   ずらす量が大きすぎると曲がりの影響が出て、小さすぎると引き算で桁が落ちる。
%   中心差分では、x の大きさの eps^(1/3) 倍（約 6e-6 倍）くらいがちょうどよい。
%
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」（説明用の例）
arguments
    f (1,1) function_handle
    x (:,1) double {mustBeNonempty, mustBeFinite}
end

for j = numel(x):-1:1
    h = nthroot(eps, 3)*max(abs(x(j)), 1);
    d = zeros(size(x));
    d(j) = h;
    J(:, j) = (f(x + d) - f(x - d))/(2*h);
end
end
