function addPanelLabels(ax, labels)
%ADDPANELLABELS 並べたグラフの左上に (a) (b) (c) … を付ける
%   addPanelLabels(ax) は、ax の並び順に記号を付ける。
%   addPanelLabels(ax, ["A" "B"]) のように、書き方を変えられる。
%   グラフの題の場所を使うので、tiledlayout が高さを空けてくれて、ほかの字と重ならない。
%   すでに題があるときは、記号のうしろに題を残す。
%
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」（説明用の例）
arguments
    ax (1,:) matlab.graphics.axis.Axes
    labels (1,:) string = "(" + string(char('a' + (0:numel(ax)-1))') + ")"
end
if numel(labels) ~= numel(ax)
    error("addPanelLabels:count", "グラフは %d 個ですが、記号は %d 個です。", numel(ax), numel(labels))
end
for k = 1:numel(ax)
    old = join(string(ax(k).Title.String));
    title(ax(k), strip(labels(k) + " " + old), FontWeight="bold")
    ax(k).TitleHorizontalAlignment = "left";
end
end
