function in = speed_input(p, P, I, cfg, model)
%SPEED_INPUT 制御のモデル speed_pi を動かすための SimulationInput を作る
%   in = speed_input(v2, P, I, cfg)。いくつも並べて sim(in) に渡すと、まとめて動かせる。
%   p は R・L・K・J・b・Tf、cfg は目標・負荷・電圧の上限など（main.m の「設定」）。
%   model は動かすモデルの名前（省くと "speed_pi"）。
%   自分で組み立てた speed_pi に目標などの数を直接書いた場合は、cfg を変えてもモデルの数は変わらない。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    p (1,1) struct
    P (1,1) double {mustBeFinite}
    I (1,1) double {mustBeFinite}
    cfg (1,1) struct
    model (1,1) string = "speed_pi"
end

in = Simulink.SimulationInput(model);
for field = string(fieldnames(p))'
    in = setVariable(in, field, p.(field));
end
in = setVariable(in, "P", P);
in = setVariable(in, "I", I);
for field = ["r_rad" "t_ref" "TL" "t_load" "Vmax"]
    in = setVariable(in, field, cfg.(field));
end
in = set_solver(in, cfg.stopTime, cfg);
end
