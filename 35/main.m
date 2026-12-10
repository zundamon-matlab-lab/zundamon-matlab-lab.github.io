% main.m：データから図と表まで全部作り直す（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% Simulink のモデル（models/ の motor_v1.slx・motor_v2.slx・speed_pi.slx）が要る
clear; close all
addpath('models')
if ~exist('results', 'dir')
    mkdir('results')
end
rng(0)
run('s1_data.m')       % データを読む
run('s2_identify.m')   % 同定
run('s3_validate.m')   % 確かめ
run('s4_design.m')     % 設計
run('s5_robust.m')     % ばらつき
run('s6_figures.m')    % 図と表
diary('results/version.txt')
ver
diary off
