function [b, a] = designNotch(f0, width, Fs)
%DESIGNNOTCH 1 つの周波数だけを止めるノッチフィルター（2 次）の係数を作る
%   [b, a] = designNotch(f0, width, Fs) は、f0 [Hz] を 0 にするフィルターの係数を返す。
%   width [Hz] は止める幅で、f0 の両側で大きさが 1/√2（-3 dB）になる所の間隔。
%
%   伝達関数は H(z) = g (1 - 2 cos(w) z^-1 + z^-2) / (1 - 2 g cos(w) z^-1 + (2g - 1) z^-2)。
%   w = 2 pi f0/Fs、g = 1/(1 + tan(pi width/Fs))。分子が、z = exp(jw) でちょうど 0 になる。
%   幅を狭くすると、近くの本当の信号は残るが、効き始めるまでの時間（およそ 1/(pi width) 秒）が延びる。
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
arguments
    f0 (1,1) double {mustBePositive}
    width (1,1) double {mustBePositive}
    Fs (1,1) double {mustBePositive}
end

if f0 >= Fs/2
    error("designNotch:tooFast", "%g Hz は、1 秒に %g 回の記録で扱える範囲（%g Hz）の外です。", f0, Fs, Fs/2)
end
if width >= Fs/2
    error("designNotch:tooWide", "止める幅 %g Hz が広すぎます。", width)
end
g = 1/(1 + tan(pi*width/Fs));
c = cos(2*pi*f0/Fs);
b = g*[1, -2*c, 1];
a = [1, -2*g*c, 2*g - 1];
end
