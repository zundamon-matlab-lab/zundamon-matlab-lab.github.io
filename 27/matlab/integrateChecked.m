function [Q, report] = integrateChecked(f, a, b, options)
%INTEGRATECHECKED 式を a から b まで積分し、別のやり方の答えと合うかも確かめる
%   Q = integrateChecked(f, a, b) は、f を a から b まで積分した値を返す。
%   a・b には -Inf・Inf も使える。f に点（.^ や .*）を付け忘れていても、
%   いつも同じ数を返す式でも計算できる（1 つずつ渡す形に、自動で切りかえる）。
%
%   [Q, report] = integrateChecked(...) の report は構造体：
%     whole       integral に 1 回で渡した答え
%     split       区間を区切って、許すずれも小さくして足した答え（Q はこちら）
%     difference  2 つの差
%     agree       差が、RelTol と AbsTol で決めた幅より小さいか
%     breaks      区切った場所
%
%   integral は、決まった場所の値だけを見て区間を細かくするので、とても細い山が
%   あると、気づかずに飛ばすことがある。そこで、先に細かく見回して、いちばん
%   大きい所でも区切る。2 つの答えが合わないときは警告を出す。
%
%   名前で変えられる設定：
%     Breaks   自分で決める区切り（切りかわる時刻、とがった所など）
%     Scale    無限大までの積分で、おもに値がある幅のめやす（はじめは 1）
%     RelTol, AbsTol  2 つの答えの差を、ここまで許す（はじめは 1e-6 と 1e-10）
%
% ずんだもんmatlab研究室 27本目「式を integral で積分する」（説明用の例）
arguments
    f (1,1) function_handle
    a (1,1) double {mustBeNonNan}
    b (1,1) double {mustBeNonNan}
    options.Breaks (1,:) double {mustBeFinite} = zeros(1, 0)
    options.Scale  (1,1) double {mustBePositive, mustBeFinite} = 1
    options.RelTol (1,1) double {mustBePositive} = 1e-6
    options.AbsTol (1,1) double {mustBePositive} = 1e-10
end
if a >= b
    error("integrateChecked:badInterval", "a は b より小さい数にします。")
end

f = elementwise(f, a, b, options.Scale);

% ---- 区切る場所：全体を 10 個に分ける所、いちばん大きい所、自分で決めた所 ----
places = spread(a, b, options.Scale, 20001);
size_ = abs(f(places));
size_(~isfinite(size_)) = -1;             % はしで Inf になる式（log x の 0 など）は、ほかの点で探す
[~, top] = max(size_);
breaks = [spread(a, b, options.Scale, 11), places(top), options.Breaks];
breaks = unique(breaks(breaks > a & breaks < b));
edges = [a breaks b];

report.whole = integral(f, a, b);
report.split = 0;
for k = 1:numel(edges)-1
    report.split = report.split + integral(f, edges(k), edges(k+1), RelTol=1e-10, AbsTol=1e-13);
end
Q = report.split;
report.difference = abs(report.whole - report.split);
report.agree = report.difference <= max(options.AbsTol, options.RelTol*abs(Q));
report.breaks = breaks;
if ~report.agree
    warning("integrateChecked:disagree", ...
        "1 回で計算した答え（%.6g）と、区切って計算した答え（%.6g）が合いません。" + ...
        "とがった所や切りかわる所を Breaks で渡してください。", report.whole, report.split)
end
end

function g = elementwise(f, a, b, scale)
% 並びを渡して、1 つずつ渡したときと同じ答えが返るかを見る
x = spread(a, b, scale, 5);
x = x(x > a & x < b);
one = arrayfun(f, x);
try
    many = f(x);
    good = isequal(size(many), size(x)) && all(abs(many - one) <= 1e-9*abs(one) | ~isfinite(one));
catch
    good = false;                         % x^2 のように、並びを渡すとエラーになる式
end
if good
    g = f;
else
    g = @(x) arrayfun(f, x);
end
end

function x = spread(a, b, scale, n)
% 区間の中に n 個の場所を並べる。無限大までのときは、scale のあたりを細かくする
u = linspace(0, 1, n);
if isfinite(a) && isfinite(b)
    x = a + (b - a)*u;
    return
end
u = u(2:end-1);                           % 無限大そのものは入れない
if isfinite(a)
    x = a + scale*u./(1 - u);
elseif isfinite(b)
    x = b - scale*(1 - u)./u;
else
    x = scale*tan(pi*(u - 0.5));
end
end
