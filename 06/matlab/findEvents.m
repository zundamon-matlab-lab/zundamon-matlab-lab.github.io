function E = findEvents(t, y, level, options)
%FINDEVENTS 値がしきい値を下回って（上回って）いた区間を全部探して、表にする
%   E = findEvents(t, y, level) は、y が level 以下だった区間を 1 行ずつ並べた表を返す。
%   Side="above"      level 以上だった区間を探す
%   Hysteresis=h      level から h だけ戻るまでは、区間が続いているとみなす（戻り幅）
%   MinDuration=d     長さが d より短い区間は入れない（記録の端で切れた区間は残す）
%
%   E の列：
%     tStart / tEnd   しきい値を横切った時刻（隣の記録と直線でつないで求める）
%     duration        区間の長さ
%     tRecorded       区間の中で最初に記録した時刻（動画の T.time(k) と同じ数え方）
%     extreme / tExtreme  いちばん離れた値（below なら最小値）と、その時刻
%     nPoints         区間の中の記録の数
%     cutAtStart / cutAtEnd  記録の始め・終わりで区間が切れているか
%
% ずんだもんmatlab研究室 6本目「条件でデータを探す」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    level (1,1) double {mustBeFinite}
    options.Side (1,1) string {mustBeMember(options.Side, ["below" "above"])} = "below"
    options.Hysteresis (1,1) double {mustBeNonnegative} = 0
    options.MinDuration (1,1) double {mustBeNonnegative} = 0
end
if numel(t) ~= numel(y)
    error("findEvents:sizeMismatch", "時刻と値の数がちがいます（%d と %d）。", numel(t), numel(y))
end
if any(diff(t) <= 0)
    error("findEvents:timeOrder", "時刻は、小さい順に、重ならないように並べてください。")
end

s = 1;
if options.Side == "above"
    s = -1;                              % 符号を逆にすれば、上回る区間も同じ計算で探せる
end
z = s*(y - level);                       % 0 以下なら条件に合う

% 1 点ずつ、区間の中か外かを決める。中にいるときは、戻り幅をこえるまで外に出ない
inside = false(size(z));
now = false;
for k = 1:numel(z)
    if now
        now = z(k) <= options.Hysteresis;
    else
        now = z(k) <= 0;
    end
    inside(k) = now;
end
edges = diff([false; inside; false]);
first = find(edges == 1);
last  = find(edges == -1) - 1;

n = numel(first);
[tStart, tEnd, tRecorded, extreme, tExtreme, nPoints] = deal(nan(n, 1));
[cutAtStart, cutAtEnd] = deal(false(n, 1));
for i = 1:n
    a = first(i);
    b = a - 1 + find(z(a:last(i)) <= 0, 1, "last");    % 戻り幅の間にいた点を、終わりから除く
    cutAtStart(i) = a == 1;
    cutAtEnd(i)   = b == numel(z);
    tStart(i) = t(a);
    tEnd(i)   = t(b);
    if ~cutAtStart(i)
        tStart(i) = crossing(t(a-1:a), z(a-1:a));
    end
    if ~cutAtEnd(i)
        tEnd(i) = crossing(t(b:b+1), z(b:b+1));
    end
    tRecorded(i) = t(a);
    [~, j] = min(z(a:b));
    extreme(i)  = y(a+j-1);
    tExtreme(i) = t(a+j-1);
    nPoints(i)  = b - a + 1;
end
duration = tEnd - tStart;
E = table(tStart, tEnd, duration, tRecorded, extreme, tExtreme, nPoints, cutAtStart, cutAtEnd);
E = E(duration >= options.MinDuration | cutAtStart | cutAtEnd, :);
end

function tc = crossing(t, z)
% 2 点を直線でつないで、z = 0 になる時刻を求める
tc = t(1) - z(1)*(t(2) - t(1))/(z(2) - z(1));
end
