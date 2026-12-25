function [x, Fs, t] = readSignal(file, options)
%READSIGNAL 等しい間隔で測った信号の CSV を読み、抜けや欠けがないかを確かめる
%   [x, Fs, t] = readSignal(file) は、time 列 [s] と measured 列を読み、信号 x、
%   サンプリング周波数 Fs [Hz]、時刻 t [s] を返す（x と t は縦 1 列）。
%   [x, Fs, t] = readSignal(file, TimeColumn="t", ValueColumn="acc") で列の名前を変えられる。
%
%   フィルターは、点が同じ間隔で並んでいることを前提にする。
%   次のときは、理由をつけて止める。
%     列がない／欠けた値がある／時刻が増えていない／途中で記録が抜けている
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
arguments
    file (1,1) string {mustBeFile}
    options.TimeColumn  (1,1) string = "time"
    options.ValueColumn (1,1) string = "measured"
end

wanted = [options.TimeColumn options.ValueColumn];
opts = detectImportOptions(file, VariableNamingRule="preserve");
missingColumns = setdiff(wanted, string(opts.VariableNames), "stable");
if ~isempty(missingColumns)
    error("readSignal:missingColumn", "列がありません：%s", join(missingColumns, "、"))
end
opts = setvartype(opts, wanted, "double");      % 数にできない文字は NaN になる
opts.SelectedVariableNames = wanted;
D = readtable(file, opts);
t = D.(options.TimeColumn);
x = D.(options.ValueColumn);

bad = ~isfinite(t) | ~isfinite(x);
if any(bad)
    error("readSignal:missingValue", "欠けた値が %d 個あります（最初は %d 番目）。先に埋めるか、区間を分けてください。", ...
        nnz(bad), find(bad, 1))
end
if numel(t) < 4
    error("readSignal:tooFewPoints", "点が %d 個しかありません。", numel(t))
end
dt = diff(t);
if any(dt <= 0)
    error("readSignal:timeOrder", "%d 番目で時刻が増えていません。", find(dt <= 0, 1) + 1)
end
step = median(dt);
k = find(dt > 1.5*step, 1);
if ~isempty(k)
    error("readSignal:gap", "%g 秒の後の記録が抜けています（間隔 %g 秒。ふつうは %g 秒）。", t(k), dt(k), step)
end
if max(abs(dt - step)) > 0.1*step
    warning("readSignal:jitter", "測る間隔が 10%% より大きくばらついています。フィルターの答えは正確ではありません。")
end
Fs = (numel(t) - 1)/(t(end) - t(1));            % 全体の長さから求めると、時刻の丸めに強い
end
