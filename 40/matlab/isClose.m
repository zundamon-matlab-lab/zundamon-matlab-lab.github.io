function tf = isClose(a, b, options)
%ISCLOSE 小数どうしが「ほぼ同じ」かを、許す幅つきで調べる
%   tf = isClose(a, b) は、差が「大きい方の絶対値 × 1e-9」以下なら true。
%   名前つきの指定：
%     RelTol=1e-9   値の大きさに対する割合の幅
%     AbsTol=0      値の大きさによらない幅（a や b と同じ単位）
%   どちらかの幅に入っていれば true。並び（配列）どうしでも、1 つの数とでもくらべられる。
%
%   0 とくらべるときは AbsTol が要る。割合の幅は、0 の近くでは 0 になってしまうため。
%   NaN は、NaN とくらべても false。無限大は、同じ符号の無限大とだけ true。
%   single は 7 けたほどしかないので、RelTol=1e-6 のように広げる。
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
arguments
    a {mustBeNumeric, mustBeReal}
    b {mustBeNumeric, mustBeReal}
    options.RelTol (1,1) double {mustBeNonnegative} = 1e-9
    options.AbsTol (1,1) double {mustBeNonnegative} = 0
end

a = double(a);
b = double(b);
tf = abs(a - b) <= max(options.AbsTol, options.RelTol*max(abs(a), abs(b)));
same = a == b;
infinite = isinf(a) | isinf(b);              % 無限大が入ると、上の引き算ではくらべられない
tf(infinite) = same(infinite);
end
