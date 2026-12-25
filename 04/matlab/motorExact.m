function w = motorExact(p, t)
%MOTOREXACT 手で解いた式で、時刻 t の回転の速さ [rad/s] を求める
%   ブレーキあり：w = T/b + (w0 − T/b) exp(−t/τ)、時定数 τ = J/b
%   ブレーキなし：w = w0 + (T/J) t
%   モデルのつなぎ方や計算の刻みが正しいかを確かめる「答え」に使う。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    p (1,1) struct
    t double {mustBeNonnegative}
end

if p.b == 0
    w = p.w0 + p.T/p.J*t;
else
    w = p.T/p.b + (p.w0 - p.T/p.b)*exp(-p.b/p.J*t);
end
end
