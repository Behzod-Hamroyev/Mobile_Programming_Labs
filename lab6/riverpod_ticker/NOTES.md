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

## Part 4 - Errors, retry, and preserving previous data

`StateProvider` is a legacy API in Riverpod 3, so `failAfterProvider` imports it from `package:flutter_riverpod/legacy.dart`. The two `IconButton`s in the `AppBar` (wifi off / wifi) set it to `5` and back to `null`.

**Exercise 4.3 - `ref.refresh(tickerProvider.future)` vs `ref.invalidate(tickerProvider)`**

Both keep the previous rows visible during the reload. In both cases the provider goes into a loading state that still carries the old value (`isRefreshing = true`), so the `AsyncValue(:final value?, isLoading: true)` arm shows the rows with the thin progress bar instead of the full-screen spinner. The difference is what `onRefresh` gets back. `ref.refresh(tickerProvider.future)` returns a `Future<List<Tick>>` that completes when the new stream emits its first value (about 800 ms later), so the `RefreshIndicator` keeps spinning until fresh prices are on screen. `ref.invalidate` returns `void`, so `onRefresh` finishes immediately and the pull indicator disappears while the data is still loading. That is why the final code uses `ref.refresh(...future)`: it returns something awaitable, because `.future` is the provider's next value wrapped in a `Future`.

**Exercise 4.4 - reconnect vs first load**

The arms already handle it. After Retry the state still has the last prices (`hasValue = true`), so either the error-with-value arm or the `isLoading: true` arm matches before `AsyncLoading()`, and the full-screen spinner only ever shows on cold start, when there is no value at all.

`isRefreshing` is true when the provider reloads with the same dependencies because of `ref.refresh`/`ref.invalidate` (Retry, pull to refresh); `isReloading` is true when it reloads because something it `watch`es changed (for example toggling `failAfterProvider` rebuilds the feed).

**Checkpoint.** Toggling fail-after-5 shows rows with the thin bar (`isReloading = true`), then after five ticks the banner appears over the dimmed rows. Retry brings back live rows (`isRefreshing = true` while reloading), and the full-screen spinner never appeared after cold start. Retry works again each time, but while fail-after-5 is on the feed disconnects again after five more ticks; the wifi button turns it off.

Note: in Riverpod 3, right after Retry the state is still an `AsyncError` with `isLoading = true`, so the banner stays on screen until the first fresh tick arrives, then the live rows replace it.
