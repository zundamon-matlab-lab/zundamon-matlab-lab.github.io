function p = motorParameters(options)
%MOTORPARAMETERS モーターの数を、確かめてから1つの構造体にまとめる
%   p = motorParameters(Torque=1, Inertia=0.01, Brake=0.01, InitialSpeed=0)
%     p.T   トルク [N·m]
%     p.J   慣性モーメント [kg·m²]（0 より大きい）
%     p.b   ブレーキの係数 [N·m·s/rad]（0 ならブレーキなし）
%     p.w0  最初の回転の速さ [rad/s]
%   何も渡さないと、動画と同じ数になる。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    options.Torque       (1,1) double {mustBeReal, mustBeFinite} = 1
    options.Inertia      (1,1) double {mustBeReal, mustBeFinite, mustBePositive} = 0.01
    options.Brake        (1,1) double {mustBeReal, mustBeFinite, mustBeNonnegative} = 0.01
    options.InitialSpeed (1,1) double {mustBeReal, mustBeFinite} = 0
end

p = struct("T", options.Torque, "J", options.Inertia, "b", options.Brake, "w0", options.InitialSpeed);
end
