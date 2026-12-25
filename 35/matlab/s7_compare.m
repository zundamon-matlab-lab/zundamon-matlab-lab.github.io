%% s7：Simulink の答えを、自分で書いた RK4 の計算とくらべる（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s6_figures.m のあとに動かす。同じ式を別の方法で解いて、差が小さければ、モデルのつなぎ方と計算の両方が確かめられる
fprintf("\n---- s7 Simulink と RK4 ----\n")

% ---- モーターだけ（12 V と、確かめ用のデータ） ----
[tr, r12] = motor_rk4(v2, T.t, T.V, T.t(end));
[tv, rv]  = motor_rk4(v2, Tv.t, Tv.V, Tv.t(end));
gap12  = max(abs(stepSim{end} - interp1(tr, r12, T.t)));
gapVal = max(abs(wv2 - interp1(tv, rv, Tv.t)));

fprintf("モーターだけの速さの差の最大：12 V の試験 %.3g、確かめ用 %.3g rad/s\n", gap12, gapVal)

% ---- 制御つき：λ とアンチワインドアップの 2×2 ----
% speed_pi_rk4 の中の条件（目標・負荷の時刻、上限、終了時間）は動画の値で固定なので、設定を変えたときはくらべない
if ~isequal([cfg.t_ref cfg.TL cfg.t_load cfg.Vmax cfg.stopTime], [0.1 0.01 0.4 12 0.8])
    disp("制御の条件が動画と違うので、制御つきの RK4 との比較は飛ばします。")
    return
end
[quantity, viaSimulink, viaRk4] = deal([]);
for k = 1:4
    [trk, wrk, urk] = speed_pi_rk4(v2, gainP(lam2(k)), gainI(lam2(k)), char(method(k)), cfg.r_rad);
    a = evaluate(out4(k), cfg);
    q = step_metrics(trk, wrk, cfg.r_rad, cfg.t_ref, cfg.t_load);
    label = sprintf("λ %.2f %s ", lam2(k), method(k));
    quantity    = [quantity; label + ["立ち上がり [s]"; "行き過ぎ [%]"; "整定 [s]"; "落ち込み [%]"]]; %#ok<AGROW>
    viaSimulink = [viaSimulink; a.rise; a.os; a.ts; a.drop]; %#ok<AGROW>
    viaRk4      = [viaRk4; q.rise; q.os; q.ts; q.drop]; %#ok<AGROW>
    if lam2(k) == cfg.lam && method(k) == "clamping"
        gapW = max(abs(interp1(out4(k).w_sim.Time, out4(k).w_sim.Data, trk) - wrk));
    end
end

% ---- ソルバーの設定を Simulink の既定のままにすると、評価の数はどう変わるか ----
plain = speed_input(v2, P, I, cfg);
plain = setModelParameter(plain, "MaxStep", "auto", "RelTol", "1e-3");      % 符号の変わり目の設定（set_solver）は残す
rough = sim(plain);
roughMetrics = evaluate(rough, cfg);
compareTable = table(quantity, viaSimulink, viaRk4, viaSimulink - viaRk4, ...
    VariableNames=["quantity" "Simulink" "RK4" "difference"]);
disp(compareTable)
fprintf("制御つき（選んだ設計）の速さの差の最大：%.3g rad/s\n", gapW)
fprintf("既定の刻みのまま（記録 %d 点）だと、立ち上がり %.4f 秒（刻みの上限 %g 秒では %.4f 秒）\n", ...
    numel(rough.w_sim.Time), roughMetrics.rise, cfg.maxStep, final.rise)
writetable(compareTable, "results/simulink_vs_rk4.csv", Encoding="UTF-8")
