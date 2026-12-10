%%%-------------------------------------------------------------------
%%% @doc Countdown timer processes for Tutorial 8, exercise 2.
%%% @author Avinash Batchala
%%% @author Bhargav Parvatha
%%% @author Nithin Gangavarapu
%%%
%%% Each timer is a process with its own ticker.  After a configurable
%%% number of ticks it calls the supplied zero-argument function and then
%%% terminates.
%%%
%%% Public API:
%%%   start(Ticks, Fun)          -> Pid   (one tick per second)
%%%   start(Ticks, Fun, TickMs)  -> Pid   (one tick every TickMs ms)
%%%   set(Pid, Ticks)            -> ok    (set a new remaining time span)
%%%   pause(Pid)                 -> ok
%%%   resume(Pid)                -> ok
%%%   cancel(Pid)                -> ok
%%%   remaining(Pid)             -> Ticks
%%%
%%% The module is deliberately not called `timer': `timer' is already a
%%% standard-library module in Erlang.
%%%-------------------------------------------------------------------
-module(timer_process).

-export([
    start/2,
    start/3,
    set/2,
    pause/1,
    resume/1,
    cancel/1,
    remaining/1
]).

-define(DEFAULT_TICK_MS, 1000).

-record(state, {
    remaining,
    total,
    callback,
    ticker,
    tick_token,
    paused = false
}).

%% @doc Start a timer using the default tick length of one second.
-spec start(non_neg_integer(), fun(() -> any())) -> pid().
start(Ticks, Fun) ->
    start(Ticks, Fun, ?DEFAULT_TICK_MS).

%% @doc Start a timer that fires after Ticks ticks of TickMs ms each.
-spec start(non_neg_integer(), fun(() -> any()), pos_integer()) -> pid().
start(Ticks, Fun, TickMs)
    when is_integer(Ticks), Ticks >= 0,
         is_function(Fun, 0),
         is_integer(TickMs), TickMs > 0 ->
    spawn(fun() -> init(Ticks, TickMs, Fun) end).

%% @doc Set a new time span, counted from the moment this message is
%% handled.  A value of zero fires the timer immediately.
-spec set(pid(), non_neg_integer()) -> ok.
set(Timer, Ticks) when is_pid(Timer), is_integer(Ticks), Ticks >= 0 ->
    Timer ! {set, Ticks},
    ok.

%% @doc Pause the countdown.
-spec pause(pid()) -> ok.
pause(Timer) when is_pid(Timer) ->
    Timer ! pause,
    ok.

%% @doc Resume a paused countdown.
-spec resume(pid()) -> ok.
resume(Timer) when is_pid(Timer) ->
    Timer ! resume,
    ok.

%% @doc Cancel the timer.  The function is not invoked.
-spec cancel(pid()) -> ok.
cancel(Timer) when is_pid(Timer) ->
    Timer ! cancel,
    ok.

%% @doc Ask how many ticks are still left.
-spec remaining(pid()) -> non_neg_integer().
remaining(Timer) when is_pid(Timer) ->
    Timer ! {remaining, self()},
    receive
        {timer_remaining, Ticks} ->
            Ticks
    after 5000 ->
        erlang:error({timer_timeout, Timer})
    end.

%%%-------------------------------------------------------------------
%%% Internal implementation
%%%-------------------------------------------------------------------

init(Ticks, TickMs, Fun) ->
    Token = make_ref(),
    Timer = self(),
    Ticker = spawn_link(fun() -> ticker(Timer, TickMs, Token) end),
    State = #state{
        remaining = Ticks,
        total = Ticks,
        callback = Fun,
        ticker = Ticker,
        tick_token = Token
    },
    case Ticks of
        0 -> fire(State);
        _ -> loop(State)
    end.

loop(State = #state{
    remaining = Remaining,
    ticker = Ticker,
    tick_token = Token,
    paused = Paused
}) ->
    receive
        {tick, Token, Ticker} when Paused =:= false, Remaining =< 1 ->
            fire(State#state{remaining = 0});
        {tick, Token, Ticker} when Paused =:= false ->
            loop(State#state{remaining = Remaining - 1});
        {tick, Token, Ticker} ->
            %% A tick that arrives while paused is discarded.
            loop(State);
        {tick, _OtherToken, _OtherTicker} ->
            loop(State);
        pause ->
            loop(State#state{paused = true});
        resume ->
            loop(State#state{paused = false});
        {set, NewRemaining} when is_integer(NewRemaining), NewRemaining >= 0 ->
            case NewRemaining of
                0 ->
                    fire(State#state{remaining = 0, total = 0});
                _ ->
                    loop(State#state{
                        remaining = NewRemaining,
                        total = NewRemaining
                    })
            end;
        {remaining, From} when is_pid(From) ->
            From ! {timer_remaining, Remaining},
            loop(State);
        cancel ->
            Ticker ! {stop, Token},
            ok;
        _Other ->
            loop(State)
    end.

fire(#state{callback = Fun, ticker = Ticker, tick_token = Token}) ->
    Ticker ! {stop, Token},
    Fun(),
    ok.

ticker(Timer, TickMs, Token) ->
    Monitor = erlang:monitor(process, Timer),
    ticker(Timer, TickMs, Token, Monitor).

ticker(Timer, TickMs, Token, Monitor) ->
    receive
        {stop, Token} ->
            erlang:demonitor(Monitor, [flush]),
            ok;
        {'DOWN', Monitor, process, Timer, _Reason} ->
            ok
    after TickMs ->
        Timer ! {tick, Token, self()},
        ticker(Timer, TickMs, Token, Monitor)
    end.
