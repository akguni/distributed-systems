-module(clock).
-export([loop/3, start/1, get/1, start_ticker/1, init/1, ticker/2, run/3]).

% 1a)
% die uhr als prozess, Time ist der zustand (anzahl ticks), Speed die wartezeit pro tick in ms
% der state ist running oder paused
loop(Time, Speed, running) ->
    receive
        {set, Value} -> loop(Value, Speed, running); % zeit setzen
        {get, Pid} -> Pid ! {clock, Time}, loop(Time, Speed, running); % zeit an Pid schicken
        pause -> loop(Time, Speed, paused);
        resume -> loop(Time, Speed, running); % laeuft schon, nichts zu tun
        stop -> ok % prozess endet
    after Speed -> loop(Time + 1, Speed, running) % keine nachricht in Speed ms: ein tick
    end;
loop(Time, Speed, paused) ->
    receive
        {set, Value} -> loop(Value, Speed, paused);
        {get, Pid} -> Pid ! {clock, Time}, loop(Time, Speed, paused);
        pause -> loop(Time, Speed, paused); % steht schon, nichts zu tun
        resume -> loop(Time, Speed, running);
        stop -> ok
    end. % kein after, solange pausiert wird nicht gezaehlt

% self() gibt den aktuellen thred

% [adresse] ! [nachricht], [nächster schritt des absenders]
%   z.b. Pid ! {clock, Time}, loop(Time, Speed, running)

% z.b.:
%   Pid = spawn(clock, loop, [0, 1000, running]). startet die uhr bei 0, ein tick pro sekunde
%   Pid ! {get, self()}.                          fragt die zeit ab
%   flush().                                      zeigt die antwort {clock, wert} in der shell
%   Pid ! pause.   Pid ! resume.   Pid ! {set, 50}.   Pid ! stop.





% 1b)
% startet eine uhr bei 0, Speed ist die wartezeit pro tick in ms, gibt die Pid zurueck
start(Speed) -> spawn(clock, loop, [0, Speed, running]).

% z.b.:
%   Pid = clock:start(1000). startet eine uhr mit einem tick pro sekunde





% 1c)
% fragt die uhr nach der zeit und gibt sie zurueck
get(Pid) ->
    Pid ! {get, self()}, % frage senden mit der eigenen adresse
    receive
        {clock, Value} -> Value % auf die antwort warten, Value ist das ergebnis
    end.


% z.b.:
%   clock:get(Pid).













% 1d)
% der wecker startet bei jeder nachricht neu.
% z.b. wenn man alle 0.5s eine nachricht schickt.


start_ticker(Speed) -> spawn(clock, init, [Speed]). % gibt die Pid der uhr zurueck

init(Speed) -> % laeuft im neuen uhr-prozess
    Ticker = spawn(clock, ticker, [self(), Speed]), % der ticker kennt die uhr, die uhr kennt den ticker
    run(0, running, Ticker).

% der ticker schickt alle Speed ms ein tick an die uhr
ticker(Clock, Speed) ->
    receive
        stop -> ok
    after Speed -> Clock ! {tick, self()}, ticker(Clock, Speed)
    end.

% die uhr, kein after mehr, der takt kommt von aussen
run(Time, running, Ticker) ->
    receive
        {tick, Ticker} -> run(Time + 1, running, Ticker); % Ticker ist schon gebunden, passt nur auf den eigenen ticker
        {tick, _} -> run(Time, running, Ticker); % tick von jemand anderem wird verworfen
        {set, Value} -> run(Value, running, Ticker);
        {get, Pid} -> Pid ! {clock, Time}, run(Time, running, Ticker);
        pause -> run(Time, paused, Ticker);
        resume -> run(Time, running, Ticker);
        stop -> Ticker ! stop, ok % ticker mit beenden
    end;
run(Time, paused, Ticker) ->
    receive
        {tick, _} -> run(Time, paused, Ticker); % ticks werden gelesen, aber nicht gezaehlt
        {set, Value} -> run(Value, paused, Ticker);
        {get, Pid} -> Pid ! {clock, Time}, run(Time, paused, Ticker);
        pause -> run(Time, paused, Ticker);
        resume -> run(Time, running, Ticker);
        stop -> Ticker ! stop, ok
    end.

% antwort2: die uhr kennt die Pid ihres tickers und nimmt nur {tick, Ticker} mit genau dieser Pid an.

% z.b.:
%   Pid = clock:start_ticker(1000). startet uhr und ticker
%   clock:get(Pid).
