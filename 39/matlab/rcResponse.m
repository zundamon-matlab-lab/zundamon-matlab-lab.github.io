function v = rcResponse(t, u, R, C, options)
%RCRESPONSE 好きな形の入力を入れたときの、RC 回路のコンデンサの電圧
%   v = rcResponse(t, u, R, C) は、時刻 t [s] の入力 u [V] に対する電圧 [V] を返す。
%   R [Ω] と C [F] の直列回路で、コンデンサの両はしの電圧を見る（ローパスフィルター）。
%
%   入力は、点と点の間がまっすぐ（Hold="linear"、はじめの設定）か、
%   次の点まで同じ値（Hold="previous"。方形波や、段で変わる信号）と考える。
%   その形の入力に対する答えを式で計算するので、間隔が粗くても、ずれがたまらない。
%
%   V0     はじめの電圧 [V]（はじめは 0）
%   LoadR  コンデンサと並列につなぐ装置の入力抵抗 [Ω]（はじめは Inf）
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    u (:,1) double {mustBeFinite}
    R (1,1) double {mustBePositive}
    C (1,1) double {mustBePositive}
    options.V0 (1,1) double = 0
    options.LoadR (1,1) double {mustBePositive} = Inf
    options.Hold (1,1) string {mustBeMember(options.Hold, ["linear" "previous"])} = "linear"
end
if numel(t) ~= numel(u) || any(diff(t) <= 0)
    error("rcResponse:badInput", "t と u を同じ数にして、t の小さい順に並べます。")
end

gain = 1/(1 + R/options.LoadR);                  % 装置をつなぐと、落ち着く電圧が下がり……
tau  = R*C*gain;                                 % 時定数も短くなる
u = gain*u;
v = zeros(size(t));
v(1) = options.V0;
for k = 1:numel(t)-1
    h = t(k+1) - t(k);
    if options.Hold == "linear"
        slope = (u(k+1) - u(k))/h;
    else
        slope = 0;
    end
    % 入力が u(k) + slope*s のとき、落ち着いたあとの電圧は u(k) + slope*(s - tau)
    v(k+1) = u(k) + slope*(h - tau) + (v(k) - u(k) + slope*tau)*exp(-h/tau);
end
end
