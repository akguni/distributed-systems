% Erlang-Module in File ex7.erl
-module(ex7).
-export([convert/2]).
-export([maxitem/1]).
-export([diff/3]).

convert(A, inch) -> {cm, A * cm_per_inch()};
convert(A, cm) -> {inch, A / cm_per_inch()}.

cm_per_inch() -> 2.54.


maxitem([]) -> 0;
maxitem([H|T]) -> maxitem_helper(T, H).

maxitem_helper([], C) -> C;
maxitem_helper([H|T], C) when H > C -> maxitem_helper(T, H);
maxitem_helper([_|T], C) -> maxitem_helper(T, C).

diff(F, X, H) -> (F(X + H) - F(X - H)) / (2 * H).
