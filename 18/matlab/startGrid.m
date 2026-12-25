function starts = startGrid(varargin)
%STARTGRID 初めの値の候補を、全部の組み合わせにする
%   starts = startGrid([20 50], [0.1 0.5 2]) は、2 × 3 = 6 行 2 列。
%   1 行が 1 組の初めの値で、そのまま fitModel に渡せる。
%
%   fminsearch は、初めの値の近くの「くぼみ」に着くだけなので、
%   離れた所からいくつか始めて、同じ答えに集まるかを見る。
%
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」（説明用の例）
if nargin == 0
    error("startGrid:noInput", "候補を 1 つ以上渡してください。")
end
if nargin == 1
    starts = varargin{1}(:);
    return
end
grids = cell(1, nargin);
[grids{:}] = ndgrid(varargin{:});
starts = cell2mat(cellfun(@(g) g(:), grids, UniformOutput=false));
end
