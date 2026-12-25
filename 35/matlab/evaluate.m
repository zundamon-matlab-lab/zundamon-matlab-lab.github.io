function m = evaluate(out, cfg)
%EVALUATE speed_pi の結果を、要求仕様の決め方（step_metrics）で数にする
%   シミュレーションがエラーで終わっていたら、理由を出して止める。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    out (1,1) Simulink.SimulationOutput
    cfg (1,1) struct
end

if ~isempty(out.ErrorMessage)
    error("evaluate:simulationFailed", "シミュレーションが途中で止まりました：%s", out.ErrorMessage)
end
m = step_metrics(out.w_sim.Time, out.w_sim.Data, cfg.r_rad, cfg.t_ref, cfg.t_load);
end
