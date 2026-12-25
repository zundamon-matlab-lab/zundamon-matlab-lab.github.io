function in = set_solver(in, stopTime, cfg)
%SET_SOLVER 計算のしかた（ソルバー）の設定を、SimulationInput に入れる
%   MaxStep・RelTol       刻みの上限と、1歩ごとに許すずれ（評価の細かさになる）
%   ZeroCrossAlgorithm    "Adaptive"（適応）
%     Coulomb and Viscous Friction ブロックは、速さの符号（＋か−か）で摩擦の向きを決める。
%     モーターが止まっていて、回す力が摩擦に負けている間は、速さが 0 の近くで細かく行き来する。
%     既定（Nonadaptive）だと、符号の変わり目を1回ずつ追いかけて 1000 回を超え、エラーで止まる。
%     Adaptive にすると、許すずれより小さい行き来は追いかけずに先へ進む。
%   IgnoredZcDiagnostic   追いかけなかったときの警告を出さない
%   モデルには書きこまず、このシミュレーションの間だけ使う。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    in (1,1) Simulink.SimulationInput
    stopTime (1,1) double {mustBePositive}
    cfg (1,1) struct
end

in = setModelParameter(in, "StopTime", sprintf("%.15g", stopTime), ...
    "MaxStep", sprintf("%.15g", cfg.maxStep), "RelTol", sprintf("%.15g", cfg.relTol), ...
    "ZeroCrossAlgorithm", "Adaptive", "IgnoredZcDiagnostic", "none");
end
