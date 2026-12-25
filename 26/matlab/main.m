%% ニュートン法を、式がいくつでも・始める値が悪くても使える形にする（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」
%
%   1. 動画の例（x^2 - 2、atan、ダイオードの回路）を解き、うまくいかないときは理由を表に残す
%   2. 未知数が 2 つの回路（ダイオード 2 つ）を解く
%   3. 始める値を変えて、「ふつうのニュートン法」と「行きすぎを直す版」の回数をくらべる
%   4. 表（CSV）と図（PDF・PNG）を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の式を解くときは、[x, report] = newtonSolve(f, 始める値) だけで使える。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
Is = 1e-12;                       % 逆方向飽和電流 [A]（モデルの値）
Vt = 0.02585;                     % 熱電圧 [V]
R  = 1000;                        % 抵抗 [Ω]
Vs = 5;                           % 電源の電圧 [V]
starts = (0:0.025:1)';            % 3 で試す、始める値 [V]
limit  = 50;                      % 上限の回数
resultFolder = "results";

%% 解く式（0 にしたい形で書く）
square  = @(x) x^2 - 2;
noRoot  = @(x) x^2 + 1;
circuit = @(V) (Vs - V)/R - Is*expm1(V/Vt);           % 抵抗の電流 − ダイオードの電流
slope   = @(V) -1/R - Is/Vt*exp(V/Vt);                % その傾き（省いてもよい）
% 2 段の回路：電源 -[R]- v(1) -[100 Ω]- v(2)。v(1) と v(2) に、ダイオードが 1 つずつ
ladder  = @(v) [(Vs - v(1))/R - (v(1) - v(2))/100 - Is*expm1(v(1)/Vt)
                (v(1) - v(2))/100 - 100*Is*expm1(v(2)/Vt)];

%% 1・2. いろいろな場合を解いて、表にまとめる
cases = {
    "x^2-2（1 から）",               square,  1,      {}
    "x^2-2（0 から）",               square,  0,      {}
    "x^2+1（答えなし）",             noRoot,  0.7,    {}
    "atan（2 から、ふつう）",        @atan,   2,      {"Damping", false}
    "atan（2 から、直す）",          @atan,   2,      {}
    "ダイオード（0.6 V から、ふつう）", circuit, 0.6, {"Jacobian", slope, "Damping", false}
    "ダイオード（0 V から、ふつう）",   circuit, 0,   {"Jacobian", slope, "Damping", false}
    "ダイオード（0 V から、直す）",     circuit, 0,   {"Jacobian", slope}
    "ダイオード 2 つ（0 V から）",      ladder,  [0; 0], {}
    };
n = size(cases, 1);
name = string(cases(:, 1));
answer = strings(n, 1);
iterations = zeros(n, 1);
reason = strings(n, 1);
largestF = zeros(n, 1);
reports = cell(n, 1);
for k = 1:n
    [x, reports{k}] = newtonSolve(cases{k, 2}, cases{k, 3}, cases{k, 4}{:}, MaxIterations=limit);
    if reports{k}.converged
        answer(k) = join(compose("%.6f", x), ", ");
    else
        answer(k) = "なし";                            % 途中の値を、答えにしない
    end
    iterations(k) = reports{k}.iterations;
    reason(k) = reports{k}.reason;
    largestF(k) = norm(reports{k}.residual, Inf);
end
summary = table(name, answer, iterations, reason, largestF);
disp(summary)
disp(reports{8}.history)                              % 0 V から、行きすぎを直しながら進んだ記録

%% 3. 始める値を変えて、回数をくらべる
counts = nan(numel(starts), 2);
for i = 1:numel(starts)
    for j = 1:2
        [~, r] = newtonSolve(circuit, starts(i), Jacobian=slope, Damping=(j == 2), MaxIterations=limit);
        if r.converged
            counts(i, j) = r.iterations;
        end
    end
end
fprintf("%d 通りの始める値のうち、収束したのは、ふつう %d 通り、行きすぎを直す版 %d 通り\n", ...
    numel(starts), nnz(~isnan(counts(:, 1))), nnz(~isnan(counts(:, 2))))

%% 4. 残す
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
writetable(summary, fullfile(resultFolder, "summary.csv"))
writetable(table(starts, counts(:, 1), counts(:, 2), VariableNames=["start_V" "plain" "damped"]), ...
    fullfile(resultFolder, "starts.csv"))
picked = [6 7 8];
fig = plotNewton(cellfun(@(r) r.history, reports(picked)', UniformOutput=false), ...
    ["0.6 V から" "0 V から" "0 V から（直す）"], starts, counts, limit);
exportgraphics(fig, fullfile(resultFolder, "newton.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(resultFolder, "newton.png"), Resolution=300)
fprintf("%s に保存しました。\n", resultFolder)
