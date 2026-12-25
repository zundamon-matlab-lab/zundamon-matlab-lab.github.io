classdef Calibration
    %CALIBRATION 校正表で、センサーの読み（信号）を値に直す道具
    %   cal = Calibration(signal, value) は、信号 → 値 の校正表をしまう。
    %   名前つきの指定：
    %     Method="linear"   つなぎ方。"linear"（直線）・"pchip"・"spline"
    %     SignalStd=0.005   信号を 1 回読むときのばらつき（標準偏差）
    %     ValueStd=0.1      校正表の値そのものの確からしさ（標準偏差）
    %
    %   value = cal.read(signal)          信号から値へ。表の外は NaN にして警告を出す
    %   [value, u, inside] = cal.read(…)  u：値の標準偏差の見積もり、inside：表の中なら true
    %                                     （inside を受け取ると、警告は出さない）
    %   signal = cal.signalFor(value)     値から信号へ（read とちょうど逆になる）
    %
    %   表は、信号が増えると値がずっと上がるか、ずっと下がるものだけ使える。
    %   途中で向きが変わる表では、1 つの信号に 2 つの値が当てはまってしまうため。
    %
    % ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」（説明用の例）

    properties (SetAccess = private)
        Signal (:,1) double
        Value (:,1) double
        Method (1,1) string = "linear"
        SignalStd (1,1) double = 0
        ValueStd (1,1) double = 0
    end

    methods
        function cal = Calibration(signal, value, options)
            arguments
                signal (:,1) double {mustBeFinite}
                value (:,1) double {mustBeFinite}
                options.Method (1,1) string {mustBeMember(options.Method, ["linear" "pchip" "spline"])} = "linear"
                options.SignalStd (1,1) double {mustBeNonnegative} = 0
                options.ValueStd (1,1) double {mustBeNonnegative} = 0
            end
            if numel(signal) ~= numel(value) || numel(signal) < 2
                error("Calibration:size", "信号と値は、同じ数で 2 個以上にしてください。")
            end
            [cal.Signal, order] = sort(signal);
            cal.Value = value(order);
            cal.Method = options.Method;
            cal.SignalStd = options.SignalStd;
            cal.ValueStd = options.ValueStd;

            if any(diff(cal.Signal) == 0)
                error("Calibration:duplicate", "同じ信号が 2 回以上あります。平均するなど、1 つにまとめてください。")
            end
            if ~isMonotonic(cal.Value)
                error("Calibration:notMonotonic", "値が、ずっと上がるか、ずっと下がる表ではありません。")
            end
            % 点の間でも行き過ぎがないかを、細かく計算して確かめる（spline で起きやすい）
            fine = linspace(cal.Signal(1), cal.Signal(end), 50*numel(signal))';
            if ~isMonotonic(cal.interpolate(fine))
                error("Calibration:overshoot", ...
                    "%s では、点の間で行き過ぎが起きます。pchip か linear にしてください。", cal.Method)
            end
        end

        function [value, u, inside] = read(cal, signal)
            arguments
                cal (1,1) Calibration
                signal double
            end
            value = cal.interpolate(signal);
            inside = signal >= cal.Signal(1) & signal <= cal.Signal(end);
            % 信号のばらつきは、表の傾き（信号が 1 増えたときの値の増え方）をかけて値に伝わる
            step = 1e-6*(cal.Signal(end) - cal.Signal(1));
            left  = max(signal - step, cal.Signal(1));
            right = min(signal + step, cal.Signal(end));
            slope = (cal.interpolate(right) - cal.interpolate(left))./(right - left);
            u = sqrt((slope*cal.SignalStd).^2 + cal.ValueStd^2);
            u(~inside) = NaN;
            nOut = nnz(~inside & ~isnan(signal));
            if nargout < 3 && nOut > 0
                warning("Calibration:outside", ...
                    "校正表の範囲（%g〜%g）の外が %d 個あります。NaN にしました。", ...
                    cal.Signal(1), cal.Signal(end), nOut)
            end
        end

        function signal = signalFor(cal, value)
            arguments
                cal (1,1) Calibration
                value double
            end
            signal = nan(size(value));
            limits = [cal.Signal(1) cal.Signal(end)];
            for k = 1:numel(value)
                if value(k) >= min(cal.Value) && value(k) <= max(cal.Value)
                    signal(k) = fzero(@(s) cal.interpolate(s) - value(k), limits);
                end
            end
            if any(isnan(signal) & ~isnan(value), "all")
                warning("Calibration:outside", "校正表の値の範囲の外があります。NaN にしました。")
            end
        end
    end

    methods (Access = private)
        function value = interpolate(cal, signal)
            value = interp1(cal.Signal, cal.Value, signal, cal.Method, NaN);
        end
    end
end

function tf = isMonotonic(v)
d = diff(v);
tf = all(d > 0) || all(d < 0);
end
