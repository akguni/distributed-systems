-module(clock).
-export([start/1, get/1, init/1, ticker/3]).

start(Interval) ->
    spawn(clock, init, [Interval]).

get(ClockPid) ->
    ClockPid ! {get, self()},
    receive
        {clock, Value} -> Value
    end.

init(Interval) ->
    TickRef = make_ref(),
    ClockPid = self(),
    TickerPid = spawn(clock, ticker, [ClockPid, Interval, TickRef]),
    loop(0, false, true, TickerPid, TickRef).

loop(Value, Paused, Trace, TickerPid, TickRef) ->
    receive
        {set, NewValue} ->
            loop(NewValue, Paused, Trace, TickerPid, TickRef);

        {get, Pid} ->
            Pid ! {clock, Value},
            loop(Value, Paused, Trace, TickerPid, TickRef);

        pause ->
            loop(Value, true, Trace, TickerPid, TickRef);

        resume ->
            loop(Value, false, Trace, TickerPid, TickRef);

        {trace, TraceMode} ->
            loop(Value, Paused, TraceMode, TickerPid, TickRef);

        {tick, TickRef} ->
            NewValue =
                case Paused of
                    true -> Value;
                    false -> Value + 1
                end,
            trace_tick(Trace, NewValue),
            loop(NewValue, Paused, Trace, TickerPid, TickRef);

        {tick, _OtherRef} ->
            loop(Value, Paused, Trace, TickerPid, TickRef);

        stop ->
            TickerPid ! stop,
            ok
    end.

ticker(ClockPid, Interval, TickRef) ->
    receive
        stop ->
            ok
    after Interval ->
        ClockPid ! {tick, TickRef},
        ticker(ClockPid, Interval, TickRef)
    end.

trace_tick(true, Value) ->
    io:format("clock tick: ~p~n", [Value]);
trace_tick(false, _) ->
    ok.

% Using receive ... after in the clock means every handled message restarts
% the timeout, so frequent messages can delay the clock's ticks.
% The clock gives its ticker a unique reference and accepts only tick messages
% containing that reference; tick messages with a different reference are ignored.
