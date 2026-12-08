% Erlang-Module in File ex7.erl
-module(ex7).
-export([convert/2]).
-export([maxitem/1]).
-export([diff/3]).

% convert(X, Unit) ->
%    case {X, Unit} of
%      {_, cm} -> {cm, X / cm_per_inch()};
%      {_, inch} -> {inch, X * cm_per_inch()}
%  end.

convert(A, inch) -> {cm, A * cm_per_inch()};
convert(A, cm) -> {inch, A / cm_per_inch()}.

cm_per_inch() -> 2.54.


maxitem([]) -> 0;
maxitem([H|T]) -> maxitem_helper(T, H).

maxitem_helper([], C) -> C;
maxitem_helper([H|T], C) when H > C -> maxitem_helper(T, H);
maxitem_helper([_|T], C) -> maxitem_helper(T, C).

diff(F, X, H) -> (F(X + H) - F(X - H)) / (2 * H).

% Usage in the Erlang shell:
% 1> c(ex7).
% 2> ex7:convert(10, inch).
% {cm,25.4}
% 3> ex7:convert(100, cm).
% {inch,39.37007874015748}
% 4> ex7:maxitem([-2,-3]).
% -2
% 5> ex7:diff(fun(X) -> 2*X*X*X - 12*X + 3 end, 3, 1.0e-10).
% Approximately 42 (floating-point arithmetic may cause a small difference).
% ex7:convert(30, miles) has no matching function clause.
