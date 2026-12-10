%%%-------------------------------------------------------------------
%%% @doc A clock process for Tutorial 8, exercise 1.
%%% @author Avinash Batchala
%%% @author Bhargav Parvatha
%%% @author Nithin Gangavarapu
%%%
%%% The clock stores an integer time (measured in ticks).  A separate
%%% ticker process sends tick messages at a fixed interval, so the clock
%%% keeps ticking even while it is handling other messages.
%%%
%%% Public API:
%%%   start(IntervalMs)  -> Pid
%%%   get(Pid)           -> Time
%%%   set(Pid, Value)    -> ok
%%%   pause(Pid)         -> ok
%%%   resume(Pid)        -> ok
%%%   stop(Pid)          -> ok
%%%   trace(Pid, on|off) -> ok
%%%
%%% IntervalMs is the number of milliseconds between two ticks.  One
%%% tick increases the internal time by exactly one.
%%%-------------------------------------------------------------------
-module(clock).

-export([start/1, get/1, set/2, pause/1, resume/1, stop/1, trace/2]).

-record(state, {
    time = 0,
    interval,
    ticker,
    tick_token,
    paused = false,
    tracing = false
}).

%% @doc Start a clock that advances by one every IntervalMs milliseconds.
-spec start(pos_integer()) -> pid().
start(IntervalMs) when is_integer(IntervalMs), IntervalMs > 0 ->
    spawn(fun() -> init(IntervalMs) end).

%% @doc Asynchronously ask a clock for its time and wait for the reply.
-spec get(pid()) -> integer().
get(Clock) when is_pid(Clock) ->
    Clock ! {get, self()},
    receive
        {clock, Value} ->
            Value
    after 5000 ->
        erlang:error({clock_timeout, Clock})
    end.

%% @doc Set a clock's internal time.
-spec set(pid(), integer()) -> ok.
set(Clock, Value) when is_pid(Clock), is_integer(Value) ->
    Clock ! {set, Value},
    ok.

%% @doc Stop incrementing the clock; get requests keep returning the
%% current value.
-spec pause(pid()) -> ok.
pause(Clock) when is_pid(Clock) ->
    Clock ! pause,
    ok.

%% @doc Continue incrementing the clock from its current value.
-spec resume(pid()) -> ok.
resume(Clock) when is_pid(Clock) ->
    Clock ! resume,
    ok.

%% @doc Terminate the clock and its ticker.
-spec stop(pid()) -> ok.
stop(Clock) when is_pid(Clock) ->
    Clock ! stop,
    ok.

%% @doc Turn tracing on or off.
-spec trace(pid(), on | off) -> ok.
trace(Clock, on) when is_pid(Clock) ->
    Clock ! trace_on,
    ok;
trace(Clock, off) when is_pid(Clock) ->
    Clock ! trace_off,
    ok.

%%%-------------------------------------------------------------------
%%% Internal implementation
%%%-------------------------------------------------------------------

init(IntervalMs) ->
    Token = make_ref(),
    Clock = self(),
    Ticker = spawn_link(fun() -> ticker(Clock, IntervalMs, Token) end),
    loop(#state{
        interval = IntervalMs,
        ticker = Ticker,
        tick_token = Token
    }).

loop(State = #state{
    time = Time,
    ticker = Ticker,
    tick_token = Token,
    paused = Paused
}) ->
    receive
        %% Only a message carrying both the private reference and the
        %% expected ticker PID is accepted as a genuine tick.
        {tick, Token, Ticker} when Paused =:= false ->
            NewTime = Time + 1,
            log(State#state{time = NewTime}, "tick -> time ~p~n", [NewTime]),
            loop(State#state{time = NewTime});
        {tick, Token, Ticker} ->
            log(State, "tick ignored while paused (time ~p)~n", [Time]),
            loop(State);
        {tick, _OtherToken, _OtherTicker} ->
            log(State, "ignored tick with foreign token/PID~n", []),
            loop(State);
        {set, Value} when is_integer(Value) ->
            log(State, "set: ~p -> ~p~n", [Time, Value]),
            loop(State#state{time = Value});
        {set, Other} ->
            log(State, "ignored invalid set message: ~p~n", [Other]),
            loop(State);
        {get, Pid} when is_pid(Pid) ->
            log(State, "get -> {clock, ~p} to ~p~n", [Time, Pid]),
            Pid ! {clock, Time},
            loop(State);
        pause ->
            log(State, "pause at time ~p~n", [Time]),
            loop(State#state{paused = true});
        resume ->
            log(State, "resume at time ~p~n", [Time]),
            loop(State#state{paused = false});
        trace_on ->
            io:format("clock ~p: trace enabled~n", [self()]),
            loop(State#state{tracing = true});
        trace_off ->
            log(State, "trace disabled~n", []),
            loop(State#state{tracing = false});
        stop ->
            log(State, "stop at time ~p~n", [Time]),
            Ticker ! {stop, Token},
            ok;
        Other ->
            log(State, "ignored message: ~p~n", [Other]),
            loop(State)
    end.

%% The ticker is a separate process on purpose.  If the clock used
%% receive ... after directly, every non-tick message would restart the
%% timeout; under continuous get/set traffic the timeout could therefore
%% never expire.  The ticker only receives stop/DOWN messages and cannot
%% be starved by the clock's normal message traffic.
ticker(Clock, IntervalMs, Token) ->
    Monitor = erlang:monitor(process, Clock),
    ticker(Clock, IntervalMs, Token, Monitor).

ticker(Clock, IntervalMs, Token, Monitor) ->
    receive
        {stop, Token} ->
            erlang:demonitor(Monitor, [flush]),
            ok;
        {'DOWN', Monitor, process, Clock, _Reason} ->
            ok
    after IntervalMs ->
        Clock ! {tick, Token, self()},
        ticker(Clock, IntervalMs, Token, Monitor)
    end.

%% Keep the tracing code in one place.  The format string is prefixed
%% with the clock PID and its current time.
log(#state{tracing = false}, _Format, _Args) ->
    ok;
log(#state{tracing = true, time = Time}, Format, Args) ->
    io:format("clock ~p [t=~p]: " ++ Format, [self(), Time | Args]).
