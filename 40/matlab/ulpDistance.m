function n = ulpDistance(a, b)
%ULPDISTANCE 2 つの小数の間が、表せる数で何個ぶん離れているか
%   n = ulpDistance(0.1 + 0.2, 0.3) は 1（すぐとなりの数）。同じなら 0。
%   a と b は、どちらも double か、どちらも single。
%
%   「1e-16 ずれた」だけでは、大きなずれか小さなずれかわからない。何個ぶんかで見ると、
%   数の大きさによらず、丸めのずれ（数個）か、計算のまちがい（何億個）かがわかる。
%
%   しくみ：小数のビットの並びを整数として読むと、となりの小数は、となりの整数になる。
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
arguments
    a {mustBeFloat, mustBeFinite, mustBeReal}
    b {mustBeFloat, mustBeFinite, mustBeReal}
end

if ~strcmp(class(a), class(b))
    error("ulpDistance:type", "double どうしか、single どうしでくらべてください。")
end
n = abs(double(toInteger(a) - toInteger(b)));
end

function k = toInteger(x)
if isa(x, "double")
    type = "int64";
else
    type = "int32";
end
k = reshape(typecast(x(:), type), size(x));
negative = k < 0;                            % マイナスの数は、0 から離れるほど小さくなるように直す
k(negative) = intmin(type) - k(negative);
end
