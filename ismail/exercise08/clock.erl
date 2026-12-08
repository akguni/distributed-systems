-module(clock).
-export([start/1, get/1]).

start(Interval) ->
    spawn(fun() -> init(Interval) end).

get(ClockPid) ->
    ClockPid ! {get, self()},
    receive
        {clock, Value} -> Value
    end.

init(Interval) ->
    TickRef = make_ref(),
    ClockPid = self(),
    TickerPid = spawn(fun() -> ticker(ClockPid, Interval, TickRef) end),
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
%
% Usage in the Erlang shell:
% 1> c(clock).
% 2> Clock = clock:start(100). % Start a clock with 100 ms per tick.
% 3> clock:get(Clock).         % Ask for the current tick value.
% 4> Clock ! pause.            % Stop the value from increasing.
% 5> Clock ! {set, 10}.       % Set the value while paused.
% 6> clock:get(Clock).         % Returns 10.
% 7> Clock ! resume.           % Continue increasing from 10.
% 8> Clock ! {trace, false}.  % Turn off tick logging.
% 9> Clock ! {trace, true}.   % Turn tick logging back on.
% 10> Clock ! stop.            % Stop the clock and its ticker process.
