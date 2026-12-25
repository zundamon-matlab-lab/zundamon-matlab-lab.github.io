% 電源の電圧を 1〜10 V に変えて、ダイオードの電圧と電流を求める（説明用の例）
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」
Is = 1e-12;     % 逆方向飽和電流（モデルの値）[A]
Vt = 0.02585;   % 熱電圧 [V]（約 27 ℃）
R = 1000;       % 抵抗 [Ω]
VsList = 1:10;  % 電源の電圧 [V]
Vd = zeros(size(VsList));
for k = 1:numel(VsList)
    h = @(V) (VsList(k) - V) / R - Is * (exp(V / Vt) - 1);
    fprintf('Vs = %g V: h(0) = %g A, h(0.8) = %g A\n', VsList(k), h(0), h(0.8));   % 両はしの符号
    Vd(k) = fzero(h, [0 0.8]);
end
Vd
Id_mA = (VsList - Vd) / R * 1000
% 電源の電圧とダイオードの電圧
plot(VsList, Vd, 'o-')
ylim([0 0.8])
xlabel('電源の電圧 Vs [V]')
ylabel('ダイオードの電圧 [V]')
