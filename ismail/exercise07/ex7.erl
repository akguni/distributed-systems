% Erlang-Module in File ex7.erl
-module(ex7).
-export([convert/2]).

convert(A, inch) -> {cm, A * cm_per_inch()};
convert(A, cm) -> {inch, A / cm_per_inch()}.

cm_per_inch() -> 2.54.
