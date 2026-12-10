# Erlang Exercises: Commands

Run all commands from the `erlang/` directory.

## Compile everything

```sh
erlc -Wall -o ex7 ex7/ex7.erl
erlc -Wall -o ex8 ex8/clock.erl ex8/timer_process.erl
```

## Start an Erlang shell

Start the shell with both exercise directories on the code path:

```sh
erl -pa ex7 -pa ex8
```

Reload modules in an already-running shell after recompiling:

```erlang
code:add_patha("ex7").
code:add_patha("ex8").
l(ex7).
l(clock).
l(timer_process).
```

## Tutorial 7: Sequential Erlang

```erlang
ex7:convert(10, inch).
ex7:convert(100, cm).
ex7:convert(30, miles).
ex7:maxitem([]).
ex7:maxitem([-2,-3]).
ex7:maxitem([1,2,3,1]).
ex7:maxitem_trace([4,1,7,2]).
F = fun(X) -> 2 * X * X * X - 12 * X + 3 end.
ex7:diff(F, 3, 1.0e-10).
```

## Tutorial 8: Clock

```erlang
C = clock:start(500).
timer:sleep(1600).
clock:get(C).
clock:trace(C, on).
timer:sleep(1100).
clock:pause(C).
timer:sleep(1000).
clock:get(C).
clock:resume(C).
timer:sleep(1100).
clock:get(C).
clock:set(C, 100).
clock:get(C).
clock:trace(C, off).
clock:stop(C).
```

## Tutorial 8: Timer

```erlang
Parent = self().
T = timer_process:start(50000, fun() -> Parent ! done end, 100).
timer_process:remaining(T).
timer_process:set(T, 3).
timer_process:pause(T).
timer:sleep(300).
timer_process:remaining(T).
timer_process:resume(T).
receive done -> done after 2000 -> timeout end.
```

## Tutorial 8: Cancelled timer

```erlang
T2 = timer_process:start(100, fun() -> Parent ! should_not_fire end, 50).
timer_process:cancel(T2).
timer:sleep(300).
receive should_not_fire -> fired after 0 -> cancelled end.
```

## Quit the Erlang shell

```erlang
halt().
```
