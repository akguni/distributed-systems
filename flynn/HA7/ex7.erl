-module(ex7).
-export([convert/2, maxitem/1, diff/3]).

% 1a
convert(Amount, inch) -> {cm, Amount * 2.54};
convert(Amount, cm) -> {inch, Amount / 2.54}.
% beispiele:
%   ex7:convert(10, inch).  ergibt {cm,25.4}
%   ex7:convert(100, cm).   ergibt {inch,39.37007874015748}
%   ex7:convert(30, miles). ergibt einen fehler (function_clause), keine klausel passt

% haskell:
%   data Unit = Inch | Cm
%
%   convert :: Double -> Unit -> (Unit, Double)
%   convert amount Inch = (Cm, amount * 2.54)
%   convert amount Cm = (Inch, amount / 2.54)







% 1b    --pattern matching
maxitem([]) -> 0; % leere liste = 0
maxitem([H | T]) -> maxitem(T, H). % header und tail   //hasekll: (x:xs)
% beispiele:
%   ex7:maxitem([]).        ergibt 0
%   ex7:maxitem([-2,-3]).   ergibt -2
%   ex7:maxitem([1,2,3,1]). ergibt 3

% 1b
%   maxitem([], Max) -> Max;
%   maxitem([H | T], Max) when H > Max -> maxitem(T, H);
%   maxitem([_ | T], Max) -> maxitem(T, Max).

% 1c    --ausgabe bei jedem schritt
maxitem([], Max) ->
    io:format("liste leer, ergebnis: ~p~n", [Max]), % ~p gibt den wert aus, ~n = zeilenumbruch
    Max;
maxitem([H | T], Max) when H > Max -> % wenn H groesser ist: neues maximum
    io:format("~p > ~p, neues maximum ~p, rest ~p~n", [H, Max, H, T]),
    maxitem(T, H);
maxitem([H | T], Max) -> % sonst bleibt Max
    io:format("~p <= ~p, maximum bleibt ~p, rest ~p~n", [H, Max, Max, T]),
    maxitem(T, Max).


%   ex7:maxitem([1,3,2]).




% 1d
diff(F, X, H) -> (F(X + H) - F(X - H)) / (2 * H). % f ist eine funktion die übergeben wird

%   F = fun(X) -> 2*X*X*X - 12*X + 3 end.
%   ex7:diff(F, 3, 1.0e-10).

