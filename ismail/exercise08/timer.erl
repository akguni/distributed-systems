-module(timer).
-export([start/3, cancel/1, loop/3]).

start(TickInterval, Span, Function) ->
    spawn(timer, loop, [TickInterval, Span, Function]).

cancel(TimerPid) ->
    TimerPid ! cancel.

loop(TickInterval, Remaining, Function) ->
    case Remaining =< 0 of
        true ->
            Function();
        false ->
            receive
                cancel ->
                    ok
            after TickInterval ->
                case Remaining of
                    1 ->
                        Function();
                    _ ->
                        loop(TickInterval, Remaining - 1, Function)
                end
            end
    end.

% Usage in the Erlang shell:
% 1> c(timer).
% 2> Pid = timer:start(100, 5, fun() -> io:format("done~n") end).
% The callback runs after five ticks, each 100 milliseconds apart.
% To cancel before the callback runs:
% 3> timer:cancel(Pid).
