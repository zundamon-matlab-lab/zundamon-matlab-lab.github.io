function [Is, Vt] = diodeAtTemperature(T, options)
%DIODEATTEMPERATURE 温度 T [℃] での、逆方向飽和電流と熱電圧
%   基準の温度での値から、回路シミュレーター SPICE のダイオードのモデルと同じ形の式で換算する。
%     Vt = Vt0 * (T/T0)
%     Is = Is0 * (T/T0)^Xti * exp(Eg/Vt0 * (1 - T0/T))    （T・T0 は絶対温度 [K]）
%   Eg = 1.11 と Xti = 3 は、SPICE の初期値（シリコンの pn 接合）。
%   本物の部品で使うときは、データシートの値か、測った値に合わせる。
%
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」（説明用の例）
arguments
    T double {mustBeGreaterThan(T, -273.15)}
    options.Is0 (1,1) double {mustBePositive} = 1e-12     % 基準の温度での値 [A]
    options.Vt0 (1,1) double {mustBePositive} = 0.02585   % 基準の温度での値 [V]
    options.T0  (1,1) double = 26.85                      % 基準の温度 [℃]（300 K）
    options.Eg  (1,1) double = 1.11                       % バンドギャップ [eV]
    options.Xti (1,1) double = 3
end

ratio = (T + 273.15)/(options.T0 + 273.15);
Vt = options.Vt0*ratio;
Is = options.Is0*ratio.^options.Xti.*exp(options.Eg/options.Vt0*(1 - 1./ratio));
end
