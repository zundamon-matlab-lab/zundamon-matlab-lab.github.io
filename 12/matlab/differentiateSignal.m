function [dx, dxError, noise] = differentiateSignal(t, x, window, order)
%DIFFERENTIATESIGNAL ノイズのある測定値の傾きを、まわりの点への当てはめで求める
%   dx = differentiateSignal(t, x, window) は、時刻ごとに、幅 window（t と同じ単位）の中の点へ
%   2 次の曲線を最小二乗で当てはめ、その時刻での傾きを返す。点の数は x と同じ。
%   dx = differentiateSignal(t, x, window, order) で、曲線の次数を変えられる。
%   [dx, dxError, noise] = ... の dxError は、ばらつきによる dx の標準不確かさ、noise は、
%   当てはめた曲線からのずれで見積もった、点ごとのばらつき。
%
%   測る間隔がそろっていなくても使える。両端では、窓を内側へずらして同じ幅を使う。
%   窓が広すぎると、急な変化がなまる（このずれは dxError に入らない）。窓の幅は
%   chooseDerivativeWindow で決める。
%
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double {mustBeFinite, mustBeEqualLength(x, t)}
    window (1,1) double {mustBePositive}
    order (1,1) double {mustBeInteger, mustBePositive, mustBeLessThan(order, 6)} = 2
end

n = numel(t);
if n < 2 || any(diff(t) <= 0)
    error("differentiateSignal:timeOrder", "時刻は 2 つ以上、小さい順に並べてください。")
end
if window > t(end) - t(1)
    error("differentiateSignal:windowTooLong", "窓の幅 %g が、記録の長さ %g より長くなっています。", window, t(end) - t(1))
end

half = window/2;
tiny = 1e-9*window;                                    % 時刻の丸めのための、わずかなゆとり
dx = zeros(n, 1);
gain = zeros(n, 1);
variance = zeros(n, 1);
first = 1;
last = 1;
for i = 1:n
    from = min(max(t(i) - half, t(1)), t(end) - window);
    while t(first) < from - tiny
        first = first + 1;
    end
    while last < n && t(last+1) <= from + window + tiny
        last = last + 1;
    end
    use = first:last;
    if numel(use) < order + 2
        error("differentiateSignal:tooFewPoints", "%g の窓に %d 点しか入りません。窓を広げてください。", window, numel(use))
    end
    z = (t(use) - t(i))/half;                          % 今の時刻を 0、窓の端を 1 くらいにそろえる
    [Q, R] = qr(z.^(0:order), "econ");
    c = R\(Q'*x(use));                                 % c(2) が、今の時刻での傾き
    unitError = R\eye(order + 1);
    dx(i) = c(2)/half;
    gain(i) = norm(unitError(2, :))/half;              % x のばらつきが、傾きで何倍になるか
    variance(i) = sum((x(use) - Q*(Q'*x(use))).^2)/(numel(use) - order - 1);
end
noise = sqrt(mean(variance));
dxError = noise*gain;
end

function mustBeEqualLength(a, b)
if numel(a) ~= numel(b)
    error("differentiateSignal:sizeMismatch", "時刻と値の数が違います（%d と %d）。", numel(b), numel(a))
end
end
