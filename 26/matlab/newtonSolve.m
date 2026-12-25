function [x, report] = newtonSolve(f, x0, options)
%NEWTONSOLVE ニュートン法で f(x) = 0 を解く。式と未知数は、いくつでもよい
%   x = newtonSolve(f, x0) は、始める値 x0 から探した答えを返す。
%     未知数が 1 つ：f は 1 つの数を受け取り、1 つの数を返す
%     未知数が n 個：f は n 行 1 列を受け取り、n 行 1 列（式 n 本の値）を返す
%   収束しなかったときは、警告を出して、最後の値を返す。
%
%   [x, report] = newtonSolve(...) は、警告のかわりに、くわしい結果を構造体で返す。
%     converged   収束したか（true / false）
%     reason      "converged"・"maxIterations"（上限の回数）・"singular"（傾きが 0 など）・
%                 "stuck"（どう縮めても 0 に近づかない）・"notFinite"（値が NaN か Inf）
%     message     その説明
%     iterations  くり返した回数
%     residual    f(x)（0 に近いはず）
%     history     1 回ごとの記録（値・|f|・動かした量・縮めた割合）の表
%
%   名前で変えられる設定：
%     Jacobian       傾きの式。省くと、差分で計算する（numericalJacobian）
%     StepTolerance  動かす量がこれ以下になったら収束とみなす（はじめは 1e-10）
%     MaxIterations  上限の回数（はじめは 50）
%     Damping        行きすぎを直すか（はじめは true）。|f| が小さくならない一歩は、
%                    半分、また半分と縮めてから進む。false なら動画と同じ、ふつうのニュートン法
%
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」（説明用の例）
arguments
    f (1,1) function_handle
    x0 (:,1) double {mustBeNonempty, mustBeFinite}
    options.Jacobian function_handle {mustBeScalarOrEmpty} = function_handle.empty
    options.StepTolerance (1,1) double {mustBePositive} = 1e-10
    options.MaxIterations (1,1) double {mustBePositive, mustBeInteger} = 50
    options.Damping (1,1) logical = true
end

x = x0;
F = f(x);
if ~isequal(size(F), size(x))
    error("newtonSolve:sizeMismatch", "未知数は %d 個ですが、f は %d 行 %d 列を返しました。同じ数の縦の並びにします。", ...
        numel(x), size(F, 1), size(F, 2))
end
if ~isUsable(F)
    error("newtonSolve:badStart", "始める値での f が、NaN・Inf・複素数のどれかです。始める値を変えてください。")
end

rows = zeros(options.MaxIterations + 1, numel(x) + 4);  % 回数・x・|f|・動かした量・縮めた割合
rows(1, :) = [0 x' norm(F) NaN NaN];
n = 0;
reason = "";
while reason == "" && n < options.MaxIterations
    if isempty(options.Jacobian)
        J = numericalJacobian(f, x);
    else
        J = options.Jacobian(x);
    end
    if ~isUsable(J) || rcond(J) < eps
        reason = "singular";
        break
    end
    step = -J\F;                                      % 接線が 0 になる所まで動く量
    ratio = 1;
    if norm(step, Inf) <= options.StepTolerance*max(1, norm(x, Inf))
        reason = "converged";
    elseif options.Damping
        while ~isUsable(f(x + ratio*step)) || norm(f(x + ratio*step)) > (1 - 1e-4*ratio)*norm(F)
            ratio = ratio/2;
            if ratio < 2^-30
                reason = "stuck";
                break
            end
        end
    elseif ~isUsable(f(x + step))
        reason = "notFinite";
    end
    if reason == "stuck" || reason == "notFinite"
        break
    end
    x = x + ratio*step;
    F = f(x);
    n = n + 1;
    rows(n + 1, :) = [n x' norm(F) norm(ratio*step, Inf) ratio];
end
if reason == ""
    reason = "maxIterations";
end

report.converged  = reason == "converged";
report.reason     = reason;
report.message    = explain(reason, options.MaxIterations);
report.iterations = n;
report.residual   = F;
report.history    = table(rows(1:n+1, 1), rows(1:n+1, 2:end-3), rows(1:n+1, end-2), rows(1:n+1, end-1), ...
    rows(1:n+1, end), VariableNames=["iteration" "x" "normF" "step" "ratio"]);
if ~report.converged && nargout < 2
    warning("newtonSolve:notConverged", "収束していません：%s", report.message)
end
end

function tf = isUsable(v)
tf = isreal(v) && all(isfinite(v), "all");
end

function text = explain(reason, limit)
switch reason
    case "converged"
        text = "収束しました。";
    case "maxIterations"
        text = "上限の " + limit + " 回で止めました。始める値を変えるか、上限を増やします。";
    case "singular"
        text = "傾きが 0（または、ほぼ 0）で、次に進めません。始める値を変えます。";
    case "stuck"
        text = "どう縮めても 0 に近づきません。答えがないか、谷の底に入っています。";
    case "notFinite"
        text = "次の値で、f が NaN・Inf・複素数のどれかになりました。Damping を true にするか、始める値を変えます。";
end
end
