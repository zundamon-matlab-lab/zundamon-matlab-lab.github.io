function x = stableQuadratic(a, b, c)
%STABLEQUADRATIC 2 次方程式 a x^2 + b x + c = 0 を、桁落ちしないように解く
%   x = stableQuadratic(a, b, c) は、2 つの実数の解を小さい順に返す（重なるときは同じ値が 2 つ）。
%
%   公式の (-b ± √(b²-4ac))/(2a) は、4ac が b² よりずっと小さいと、片方が
%   「ほとんど同じ数どうしの引き算」になり、けたが消える。
%   そこで、足し算になる方の解だけを公式で求め、もう片方は
%   「2 つの解をかけると c/a」という関係から求める。
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
arguments
    a (1,1) double {mustBeFinite, mustBeNonzero}
    b (1,1) double {mustBeFinite}
    c (1,1) double {mustBeFinite}
end

d = b^2 - 4*a*c;
if d < 0
    error("stableQuadratic:noRealRoot", "実数の解がありません（b^2 - 4ac = %g）。", d)
end
if b >= 0
    q = -(b + sqrt(d))/2;                    % b と √ の符号をそろえるので、引き算にならない
else
    q = -(b - sqrt(d))/2;
end
if q == 0                                    % b も c も 0 のとき
    x = [0 0];
else
    x = sort([q/a, c/q]);
end
end
