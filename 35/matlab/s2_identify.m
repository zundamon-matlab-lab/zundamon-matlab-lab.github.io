%% s2：データからモーターの数（R・K・b1・J1）を求める（同定 v1。説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s1_data.m のあとに動かす（A・Vs・iss・wss・stepData を使う）
fprintf("\n---- s2 同定 v1 ----\n")
line0 = polyfit(A.i, A.V, 1);             % 原点を通るか確かめる（切片がほぼ 0）
R  = A.i \ A.V;                           % 原点を通る直線の傾き
K  = wss(:) \ (Vs(:) - R*iss(:));         % 逆起電力・トルクの係数
b1 = wss(:) \ (K*iss(:));                 % 粘性摩擦だけと考えたときの係数
T  = stepData{end};                       % 12 V のデータ
k63 = find(T.w >= 0.632*wss(end), 1);     % 落ち着く値の 63.2% を最初に超えた行
tau = T.t(k63) - 0.05;                    % 時定数（0.05 秒で電圧をかけた）
J1  = tau*(R*b1 + K^2)/R;
v1  = struct("R", R, "L", cfg.L_catalog, "K", K, "J", J1, "b", b1, "Tf", 0);

fprintf("拘束試験の直線：傾き %.4f Ω、切片 %.4f V\n", line0(1), line0(2))
fprintf("R = %.4f Ω、K = %.5f V·s/rad、b1 = %.4g、時定数 %.3f 秒、J1 = %.4g kg·m²\n", R, K, b1, tau, J1)
fprintf("電圧ごとの b：%s（遅いほど大きい → 足りないものがある）\n", join(compose("%.3g", K*iss./wss), "、"))
