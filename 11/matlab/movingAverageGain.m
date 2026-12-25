function g = movingAverageGain(f, window, Fs)
%MOVINGAVERAGEGAIN window 点の移動平均で、周波数 f の波の振幅が何倍になるか
%   g = movingAverageGain(f, window, Fs) は、f と同じ大きさの 0〜1 の数を返す。
%   1 ならそのまま残り、0 なら消える。窓がちょうど波の 1 周期の整数倍のとき、0 になる。
%   （測定の両端では、窓に入る点が減るので、この式のとおりにはならない）
%
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」（説明用の例）
arguments
    f double {mustBeNonnegative}
    window (1,1) double {mustBeInteger, mustBePositive}
    Fs (1,1) double {mustBePositive}
end

a = pi*f/Fs;
g = abs(sin(window*a)./(window*sin(a)));
g(sin(a) == 0) = 1;                      % 0 Hz（ずっと同じ値）は、そのまま残る
end
