%%%-------------------------------------------------------------------
%%% @doc Solutions for Tutorial 7, exercise 1 (sequential Erlang).
%%%-------------------------------------------------------------------
-module(ex7).

-export([convert/2, maxitem/1, maxitem_trace/1, diff/3]).

%% @doc Convert between centimetres and inches.
%%
%% Note that the second argument describes the unit of the supplied
%% value.  Any other unit (for example `miles') causes a function_clause
%% exception; that is exactly what happens for ex7:convert(30, miles).
-spec convert(number(), inch | cm) -> {cm | inch, float()}.
convert(Amount, inch) ->
    {cm, Amount * 2.54};
convert(Amount, cm) ->
    {inch, Amount / 2.54}.

%% @doc Return the largest item of a non-empty list.  The empty list has
%% the neutral result 0, as required by the exercise.
-spec maxitem([number()]) -> number().
maxitem([]) ->
    0;
maxitem([Head | Tail]) ->
    maxitem(Tail, Head).

%% Private helper from the hint: the first argument is the remaining
%% list, the second one the maximum found so far.
-spec maxitem([number()], number()) -> number().
maxitem([], Maximum) ->
    Maximum;
maxitem([Head | Tail], Maximum) ->
    maxitem(Tail, max(Head, Maximum)).

%% @doc Same as maxitem/1, but prints every recursive step.  Keeping the
%% tracing variant separate means maxitem/1 itself stays free of side
%% effects.
-spec maxitem_trace([number()]) -> number().
maxitem_trace([]) ->
    io:format("maxitem([]) -> 0~n"),
    0;
maxitem_trace([Head | Tail]) ->
    io:format("maxitem(~p): start with maximum ~p~n", [[Head | Tail], Head]),
    maxitem_trace(Tail, Head).

-spec maxitem_trace([number()], number()) -> number().
maxitem_trace([], Maximum) ->
    io:format("maxitem([], ~p) -> ~p~n", [Maximum, Maximum]),
    Maximum;
maxitem_trace([Head | Tail], Maximum) ->
    NewMaximum = max(Head, Maximum),
    io:format(
        "maxitem(~p, ~p): compare ~p with ~p -> new maximum ~p~n",
        [[Head | Tail], Maximum, Head, Maximum, NewMaximum]
    ),
    maxitem_trace(Tail, NewMaximum).

%% @doc Numerically differentiate F at X using step size H.
-spec diff(fun((number()) -> number()), number(), number()) -> number().
diff(F, X, H) when is_function(F, 1), H =/= 0 ->
    (F(X + H) - F(X - H)) / (2 * H).
