% 同定 v1：データからモーターの数（R・K・b1・J1）を求める（説明用の例。readtable を使わない版で、GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s2_identify.m と同じ計算。s1_data_nosim.m のあとに動かす
A = read_csv('data/locked.csv');     % 拘束試験（列は V と i）
polyfit(A.i, A.V, 1)                 % 原点を通るか確かめる（切片がほぼ 0）
R = A.i \ A.V                        % 原点を通る直線の傾き（2）
K = wss(:) \ (Vs(:) - R*iss(:))      % 0.03
(Vs - R*iss)./wss                    % 電圧ごとの K（どれも 0.0300）
b1 = wss(:) \ (K*iss(:))             % 7.4201e-06
K*iss./wss                           % 電圧ごとの b（遅いほど大きい → s3_validate_nosim.m で確かめる）
k63 = find(T.w >= 0.632*wss(4), 1);  % 落ち着く値の 63.2% を最初に超えた行
tau = T.t(k63) - 0.05                % 時定数（0.045 秒）
J1 = tau*(R*b1 + K^2)/R              % 2.0584e-05
