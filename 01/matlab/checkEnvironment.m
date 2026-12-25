function [info, products] = checkEnvironment()
%CHECKENVIRONMENT この PC の MATLAB の版と、入っている製品を調べる
%   info     構造体。release（R2026b など）・version・system・date
%   products 表。name（製品の名前）・version・release
%
%   「入っているか」を調べるだけで、ライセンスで使えるかまでは調べない。
%   計算の結果といっしょに info を残すと、どの版で計算したかを後からたどれる。
%
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」（説明用の例）

list = ver;                              % 入っている製品が、構造体の配列で返る
products = table(string({list.Name}).', string({list.Version}).', string({list.Release}).', ...
    VariableNames=["name" "version" "release"]);
products = sortrows(products, "name");

info.release = matlabRelease().Release;  % R2020b 以降
info.version = string(version);
info.system  = string(computer);
info.date    = string(datetime("now", Format="yyyy-MM-dd HH:mm:ss"));
end
