function saveSpringAnimation(file, S, options)
%SAVESPRINGANIMATION 計算した動きを、動く絵（GIF）にして保存する
%   S は simulateSpring の戻り値。発表のスライドに貼ると、本物の速さで動く。
%   FramesPerSecond（はじめは 20）を大きくすると、なめらかになり、ファイルも大きくなる。
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
arguments
    file (1,1) string {mustBeNonzeroLengthText}
    S table
    options.FramesPerSecond (1,1) double {mustBePositive, mustBeLessThanOrEqual(options.FramesPerSecond, 50)} = 20
end

times = S.time(1):1/options.FramesPerSecond:S.time(end);
x = interp1(S.time, S.position, times);
reach = max(abs(S.position));
left = -2.5*reach;                        % 壁の場所
wide = 0.6*reach;                         % おもりの幅の半分
zigzag = [0 0 repmat([1 -1], 1, 5) 0 0];  % ばねのギザギザ

fig = figure(Units="pixels", Position=[100 100 480 160], Color="w");
ax = axes(fig, Position=[0.03 0.08 0.94 0.78]);
hold(ax, "on")
plot(ax, [left left], [-1 1], "k-", LineWidth=4)
plot(ax, [0 0], [-1.1 -0.8], "k:", LineWidth=1)               % つり合いの位置
spring = plot(ax, nan, nan, "-", Color=[0.2 0.45 0.7], LineWidth=1.5);
mass = rectangle(ax, Position=[0 -0.6 2*wide 1.2], FaceColor=[0.95 0.75 0.4], LineWidth=1.2);
axis(ax, [left - 0.1*reach, reach + 2.2*wide, -1.2 1.2])
axis(ax, "off")

for k = 1:numel(times)
    spring.XData = linspace(left, x(k) - wide, numel(zigzag));
    spring.YData = 0.35*zigzag;
    mass.Position(1) = x(k) - wide;
    title(ax, sprintf("%.2f 秒　位置 %+.0f mm", times(k), x(k)*1e3), FontWeight="normal")
    shot = getframe(fig);
    if k == 1
        [picture, map] = rgb2ind(shot.cdata, 32);
        imwrite(picture, map, file, "gif", LoopCount=Inf, DelayTime=1/options.FramesPerSecond)
    else
        picture = rgb2ind(shot.cdata, map);
        imwrite(picture, map, file, "gif", WriteMode="append", DelayTime=1/options.FramesPerSecond)
    end
end
close(fig)
end
