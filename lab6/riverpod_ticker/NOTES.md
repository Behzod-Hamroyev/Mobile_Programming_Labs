# Lab 6 notes - Real-Time Data Ticker with AsyncValue

## Part 2 - Model and stream provider

**Why is the feed behind its own `Provider` instead of being constructed inside `tickerProvider`?**

So it can be replaced. Tests and the error demo override `tickFeedProvider` with a different `TickFeed` (fewer symbols, `failAfter`) without touching `tickerProvider`. It also keeps one responsibility per provider: one builds the service, the other turns it into a stream. Because `tickerProvider` uses `ref.watch(tickFeedProvider)`, when the feed changes the stream is rebuilt automatically.

**What does `autoDispose` do when the user navigates away mid-stream?**

When nothing listens to `tickerProvider` any more, Riverpod disposes it: the stream subscription is cancelled, the feed stops producing ticks and the state is thrown away. If the user comes back, the provider starts from scratch, so they see the loading state again.

**What `AsyncValue` does `tickerProvider` hold during the 800 ms delay, and what is `hasValue` at that moment?**

It holds `AsyncLoading<List<Tick>>()` and `hasValue` is `false`, because nothing has been emitted yet.

Checkpoint: with the temporary `ref.listen` the console printed a stream of `AsyncData<List<Tick>>` every 500 ms. The first `AsyncLoading` is not printed by `ref.listen`, because the listener is only called on changes, not for the initial value (in Riverpod 3 `WidgetRef.listen` has no `fireImmediately`). Reading the provider right after the first frame gives `AsyncLoading<List<Tick>>()` with `hasValue = false`.

## Part 3 - Ticker UI with AsyncValue pattern matching

**Exercise 3.3 - diagnostic when the `AsyncLoading()` arm is commented out:**

```
error • The type 'AsyncValue<List<Tick>>' isn't exhaustively matched by the switch cases since it doesn't match the pattern 'AsyncLoading<List<Tick>>()'. Try adding a wildcard pattern or cases that match 'AsyncLoading<List<Tick>>()' • lib/ticker_page.dart:15:13 • non_exhaustive_switch_expression
```

It is a compile error, not a warning, so the app cannot even be built with a missing state.

**Exercise 3.4 - why must the empty and single-symbol arms come before the general `AsyncData` arm?**

A switch expression checks the arms from top to bottom and uses the first one that matches. `AsyncData(:final value)` matches every `AsyncData`, including an empty list and a list with one element, so if it is first the two specific arms can never run. The analyzer even reports them: `This case is covered by the previous cases ... unreachable_switch_case`. I verified the empty arm by overriding the feed with `TickFeed(symbols: const [])`, and the single arm with `TickFeed(symbols: const ['BTC'])`.

**Checkpoint - all three states reachable.** Cold start shows the spinner (`AsyncLoading`), then rows update every 500 ms (`AsyncData`), and with `TickFeed(failAfter: 5)` the error text appears after five ticks (`AsyncError`).

Note: in Riverpod 3 a provider that throws is **retried automatically** by default. The state then goes straight back to `AsyncLoading` (with `isReloading = true`) and the feed restarts, so the `AsyncError` arm was never shown. I disabled it for `tickerProvider` with `retry: (retryCount, error) => null`, because this lab wants the user to retry manually with a button (Part 4).
