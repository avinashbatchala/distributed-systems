%%%-------------------------------------------------------------------
%%% @doc Solutions for Tutorial 7, exercise 1 (sequential Erlang).
%%% @author Avinash Batchala
%%% @author Bhargav Parvatha
%%% @author Nithin Gangavarapu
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
%% the neutral result 0, as required by the exercise.  The recursive path
%% is printed with io:format as required by exercise 1c.
-spec maxitem([number()]) -> number().
maxitem(List) ->
    maxitem_trace(List).

%% @doc Explicit name for the traced version of maxitem/1.
-spec maxitem_trace([number()]) -> number().
maxitem_trace([]) ->
    io:format("maxitem([]) -> 0~n"),
    0;
maxitem_trace([Head | Tail]) ->
    io:format("maxitem(~p): start with maximum ~p~n", [[Head | Tail], Head]),
    maxitem(Tail, Head).

%% Private helper from the hint: the first argument is the remaining
%% list, the second one the maximum found so far.
-spec maxitem([number()], number()) -> number().
maxitem([], Maximum) ->
    io:format("maxitem([], ~p) -> ~p~n", [Maximum, Maximum]),
    Maximum;
maxitem([Head | Tail], Maximum) ->
    NewMaximum = max(Head, Maximum),
    io:format(
        "maxitem(~p, ~p): compare ~p with ~p -> new maximum ~p~n",
        [[Head | Tail], Maximum, Head, Maximum, NewMaximum]
    ),
    maxitem(Tail, NewMaximum).

%% @doc Numerically differentiate F at X using step size H.
-spec diff(fun((number()) -> number()), number(), number()) -> number().
diff(F, X, H) when is_function(F, 1), H =/= 0 ->
    (F(X + H) - F(X - H)) / (2 * H).
