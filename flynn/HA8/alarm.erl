-module(alarm).
-export([start/3, run/3]).

% 2)
% ein timer-prozess, Ticks ist die zeitspanne, Speed die wartezeit pro tick in ms
% wenn die zeit um ist, wird Fun aufgerufen und der prozess endet
start(Speed, Ticks, Fun) -> spawn(alarm, run, [Speed, Ticks, Fun]). % gibt die Pid zurueck

run(_, 0, Fun) -> Fun(); % zeit um, Fun aufrufen
run(Speed, Ticks, Fun) when Ticks > 0 ->
    receive
    after Speed -> run(Speed, Ticks - 1, Fun) % einen tick warten, dann einen tick weniger
    end.

% z.b.:
%   alarm:start(1000, 2, fun() -> io:format("zeit um~n") end).     gibt nach 2 sekunden "zeit um" aus
