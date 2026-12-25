function w = run_motor(name, p, t, V, cfg)
%RUN_MOTOR モーターのモデル（motor_v1・motor_v2）に電圧を入れて動かし、時刻 t の速さを返す
%   p は R・L・K・J・b・Tf を入れた構造体、t・V は測った時刻と電圧。
%   動画の「数をワークスペースに置いて sim('motor_v1')」と同じことを、SimulationInput でする
%   （値はこのシミュレーションの間だけ使われ、ワークスペースの変数は変わらない）。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    name (1,1) string
    p (1,1) struct
    t (:,1) double
    V (:,1) double
    cfg (1,1) struct
end

in = Simulink.SimulationInput(name);
for field = string(fieldnames(p))'
    in = setVariable(in, field, p.(field));
end
in = setVariable(in, "Vin", timeseries(V, t));
out = sim(set_solver(in, t(end), cfg));
if ~isempty(out.ErrorMessage)
    error("run_motor:simulationFailed", "シミュレーションが途中で止まりました：%s", out.ErrorMessage)
end
w = interp1(out.w_sim.Time, out.w_sim.Data, t);      % 測った時刻にそろえる
end
