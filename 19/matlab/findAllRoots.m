function [roots, jumps] = findAllRoots(f, interval, options)
%FINDALLROOTS 区間の中で、f(x) = 0 になる x を全部探す
%   roots = findAllRoots(f, [a b]) は、区間を細かく刻んで符号の変わる所を探し、
%   1 か所ずつ fzero で求めて、次の列をもつ表を返す（x の小さい順）。
%     x      答え
%     fx     その x での f の値（0 に近いはず）
%     kind   "cross"：符号が変わる、"touch"：0 に触れるだけ（x^2 など）、
%            "edge"：区間のはしで、ちょうど 0
%
%   [roots, jumps] = findAllRoots(...) の jumps は、符号が変わるのに 0 を通らない所
%   （tan(x) や 1/x のように無限大へ飛ぶ所、段差）の x。答えには入れない。
%
%   findAllRoots(..., Points=2000) で、刻む点の数を変える（はじめは 500）。
%   刻みより近い 2 つの答えは、見のがすことがある。点の数を増やしても答えの数が
%   変わらないことを確かめるとよい。
%
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」（説明用の例）
arguments
    f (1,1) function_handle
    interval (1,2) double {mustBeFinite}
    options.Points (1,1) double {mustBeInteger, mustBeGreaterThanOrEqual(options.Points, 3)} = 500
end

a = interval(1);
b = interval(2);
if a >= b
    error("findAllRoots:badInterval", "区間は [小さい数 大きい数] の順に書きます。")
end
x = linspace(a, b, options.Points)';
y = arrayfun(f, x);                       % 1 つずつ渡すので、f に .^ がなくても動く
if ~isreal(y)
    error("findAllRoots:complex", "f の値が複素数になりました。区間を見直してください。")
end
ok = isfinite(y);
if ~all(ok)
    warning("findAllRoots:notFinite", ...
        "%d 個の点で f が NaN か Inf になりました。その点の両どなりは調べていません。", nnz(~ok))
end
s = sign(y);
h = x(2) - x(1);

found = zeros(0, 1);
kind  = strings(0, 1);
jumps = zeros(0, 1);

% ---- ちょうど 0 の点 ----
for k = find(ok & s == 0)'
    found(end+1, 1) = x(k); %#ok<*AGROW>  答えの数は、探すまでわからない
    if k == 1 || k == numel(x)
        kind(end+1, 1) = "edge";
    elseif s(k-1)*s(k+1) < 0
        kind(end+1, 1) = "cross";
    else
        kind(end+1, 1) = "touch";
    end
end

% ---- となりと符号が変わる所 ----
for k = find(ok(1:end-1) & ok(2:end) & s(1:end-1).*s(2:end) < 0)'
    r = fzero(f, [x(k) x(k+1)]);
    if goesToZero(f, r, h, [a b])
        found(end+1, 1) = r;
        kind(end+1, 1) = "cross";
    else
        jumps(end+1, 1) = r;
    end
end

% ---- 符号は変わらないが、0 に触れていそうな所（|f| の谷） ----
v = abs(y);
for k = 2:numel(x)-1
    if all(ok(k-1:k+1)) && s(k) ~= 0 && s(k-1) == s(k) && s(k) == s(k+1) ...
            && v(k) <= v(k-1) && v(k) <= v(k+1)
        [r, low] = fminbnd(@(t) abs(f(t)), x(k-1), x(k+1), optimset("TolX", 1e-10*h));
        if low <= 1e-6*max(v(k-1), v(k+1))
            found(end+1, 1) = r;
            kind(end+1, 1) = "touch";
        end
    end
end

fx = arrayfun(f, found);
roots = sortrows(table(found, fx, kind, VariableNames=["x" "fx" "kind"]), "x");
end

function tf = goesToZero(f, r, h, limits)
% 本当の答えなら、r に近づくほど |f| は小さくなる。飛んでいる所では小さくならない
size1 = around(1e-2*h);
size2 = around(max(1e-5*h, 100*eps(r)));
tf = size2 < 0.5*size1 || size1 == 0;
    function m = around(d)
        m = max(abs([f(max(r-d, limits(1))), f(min(r+d, limits(2)))]));
    end
end
