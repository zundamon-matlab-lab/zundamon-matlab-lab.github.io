% main_nosim.m：Simulink なしで、データから図と表まで全部作り直す（説明用の例。GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% Simulink のモデルのかわりに、models/ の motor_rk4.m・speed_pi_rk4.m で同じ式を解く
clear; close all
addpath('models')
if ~exist('results', 'dir')
    mkdir('results')
end
rng(0)
run('s1_data_nosim.m')       % データを読む
run('s2_identify_nosim.m')   % 同定
run('s3_validate_nosim.m')   % 確かめ
run('s4_design_nosim.m')     % 設計
run('s5_robust_nosim.m')     % ばらつき
run('s6_figures_nosim.m')    % 図と表
diary('results/version.txt')
ver
diary off
