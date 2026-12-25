function fig = plotPid(videoRuns, videoNames, tunedRuns, tunedNames, target)
%PLOTPID 左：動画の順にくらべた応答、右：ばらつきのある測定で、動画のゲインと選んだゲイン（上：速さ、下：電圧）
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
arguments
    videoRuns (:,1) cell
    videoNames (:,1) string
    tunedRuns (:,1) cell
    tunedNames (:,1) string
    target (1,1) double
end

fig = figure(Units="centimeters", Position=[2 2 18 13], Color="w");
layout = tiledlayout(fig, 2, 2, TileSpacing="compact", Padding="compact");
groups = {videoRuns, videoNames, "ばらつきなし（動画の順）"; tunedRuns, tunedNames, "測定のばらつきと負荷あり"};
styles = ["-" "--" "-"];
colors = lines(5);
for c = 1:2
    [runs, names, label] = groups{c, :};
    top = nexttile(layout, c);
    bottom = nexttile(layout, c + 2);
    hold([top bottom], "on")
    for k = 1:numel(runs)
        look = {"Color", colors(k + 3*(c-1), :), "LineStyle", styles(k), "LineWidth", 1.2, "DisplayName", names(k)};
        plot(top, runs{k}.t, runs{k}.w, look{:})
        plot(bottom, runs{k}.t, runs{k}.V, look{:})
    end
    yline(top, target, ":", HandleVisibility="off", Color=[0.3 0.3 0.3])
    title(top, label, FontWeight="normal")
    legend(top, Location="southeast", Box="off")
    ylim(top, [0 1.6*target])
    ylim(bottom, [-30 60])
    xlabel(bottom, "時間 [s]")
    ylabel(top, "速さ [rad/s]")
    ylabel(bottom, "電圧 [V]")
    linkaxes([top bottom], "x")
    grid([top bottom], "on")
    box([top bottom], "on")
    set([top bottom], FontSize=9)
end
end
