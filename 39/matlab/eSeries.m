function r = eSeries(name, lowest, highest)
%ESERIES 売っている抵抗の値（E12・E24・E96 系列）を並べる
%   r = eSeries("E24", 1e3, 1e6) は、1 kΩ から 1 MΩ までの値 [Ω] を小さい順に返す。
%   E12・E24 は ±5%、E96 は ±1% の抵抗でよく使われる（IEC 60063 で決められた値）。
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
arguments
    name (1,1) string {mustBeMember(name, ["E12" "E24" "E96"])}
    lowest (1,1) double {mustBePositive}
    highest (1,1) double {mustBeGreaterThanOrEqual(highest, lowest)}
end

e24 = [10 11 12 13 15 16 18 20 22 24 27 30 33 36 39 43 47 51 56 62 68 75 82 91]/10;
switch name
    case "E12"
        digits_ = e24(1:2:end);
    case "E24"
        digits_ = e24;
    case "E96"
        digits_ = round(10.^((0:95)/96), 2);     % 1 けたの中を、同じ倍率で 96 個に分けた値
end
decades = 10.^(floor(log10(lowest)):floor(log10(highest)));
r = digits_'*decades;
r = round(r(:), 4, "significant");               % 掛け算でできた、ごく小さな端数を落とす
r = r(r >= lowest & r <= highest);
end
