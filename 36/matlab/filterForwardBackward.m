function [y, pad] = filterForwardBackward(b, a, x, pad)
%FILTERFORWARDBACKWARD 前から 1 回、後ろから 1 回かけて、遅れをなくすフィルター
%   y = filterForwardBackward(b, a, x) は、係数 b・a のフィルターを、記録し終わった信号 x に
%   2 回（前から・後ろから）かける。遅れは打ち消し合い、大きさの応答は 1 回のときの 2 乗になる。
%
%   両端の扱い：x の両端の点を中心に、点対称に折り返した点を pad 個ずつ足し、
%   始まりの値がずっと続いていた状態から計算を始める。pad を省くと、フィルターの影響が
%   1/1000 に減るまでの点の数にする（x の点の数 - 1 まで）。
%   それでも、端の近くにはノイズが残りやすい。端の結果は使わないか、長めに記録する。
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
arguments
    b (1,:) double {mustBeNonempty, mustBeFinite}
    a (1,:) double {mustBeNonempty, mustBeFinite}
    x (:,1) double {mustBeFinite}
    pad double {mustBeScalarOrEmpty, mustBeInteger, mustBeNonnegative} = []
end

order = max([numel(b) numel(a) 2]) - 1;
b = [b zeros(1, order + 1 - numel(b))]/a(1);
a = [a zeros(1, order + 1 - numel(a))]/a(1);
radius = max([abs(roots(a)); 0]);                      % 極の大きさ。1 以上だと、出力が増え続ける
if radius >= 1
    error("filterForwardBackward:unstable", "このフィルターは不安定です（極の大きさ %.6g）。", radius)
end
if isempty(pad)
    pad = min(max(3*order, ceil(log(1e-3)/log(radius))), numel(x) - 1);
elseif pad >= numel(x)
    error("filterForwardBackward:padTooLong", "足す点 %d 個は、データの %d 点より少なくしてください。", pad, numel(x))
end

% 入力がずっと 1 のときに落ち着く、フィルターの中の状態
shiftMatrix = [-a(2:end)' [eye(order - 1); zeros(1, order - 1)]];
state = (eye(order) - shiftMatrix)\(b(2:end)' - b(1)*a(2:end)');

z = [2*x(1) - x(pad+1:-1:2); x; 2*x(end) - x(end-1:-1:end-pad)];
z = flipud(filter(b, a, z, state*z(1)));
z = flipud(filter(b, a, z, state*z(1)));
y = z(pad+1:pad+numel(x));
end
