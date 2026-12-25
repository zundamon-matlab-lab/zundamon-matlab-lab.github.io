function T = checkTolerance(motor, voltage, stopTime, tolerances)
%CHECKTOLERANCE 許容値（RelTol）を小さくしても、知りたい数が変わらないかを表にする
%   T の列：歩数、最後の速さ、電流の最大、1つ上の行からの変わり方、式の答えとのずれ
%   式の答えがない問題では「1つ上の行からの変わり方」を見る。論文に書く桁より
%   十分に小さくなった許容値を選ぶ。
%
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」（説明用の例）
arguments
    motor (1,1) struct
    voltage (1,1) double
    stopTime (1,1) double {mustBePositive}
    tolerances (:,1) double {mustBePositive, mustBeNonempty}
end

tolerances = sort(tolerances, "descend");
n = numel(tolerances);
[steps, wEnd, iPeak, maxError] = deal(zeros(n, 1));
for k = 1:n
    run = simulateMotor(motor, voltage, stopTime, RelTol=tolerances(k));
    truth = exactMotor(motor, voltage, run.data.t);
    steps(k)    = run.steps;
    wEnd(k)     = run.data.w(end);
    iPeak(k)    = run.peak.i;
    maxError(k) = max(abs(run.data.w - truth.w));
end
changeOfPeak = [NaN; abs(diff(iPeak))];
T = table(tolerances, steps, wEnd, iPeak, changeOfPeak, maxError, ...
    VariableNames=["RelTol" "steps" "wEnd_rad_s" "iPeak_A" "iPeak_change_A" "w_maxError_rad_s"]);
end
