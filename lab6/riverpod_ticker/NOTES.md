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

## Part 5 - Tests

`flutter test` runs 6 tests and all pass: 2 provider tests (`test/ticker_providers_test.dart`) and 4 widget tests (`test/ticker_page_test.dart`), including the hard case **error after data shows banner over rows**. That test uses a `StreamController<List<Tick>>`: it adds `sample`, pumps, checks `BTC` is shown with no banner, then calls `addError`, pumps, and checks that both the `MaterialBanner` and `BTC` are on screen.

Changes I had to make because the lab sheet code was written for an older Riverpod and the project uses `flutter_riverpod` 3.4:

- `flutter pub add --dev flutter_test riverpod_test mocktail` fails: `flutter_test` is already an SDK dev dependency, and `riverpod_test` only supports Riverpod 2. None of the tests use it, so only `mocktail` was added.
- `Override` (used by `harness`) is no longer exported from `flutter_riverpod.dart`; it is imported from `package:flutter_riverpod/misc.dart`.
- In the first provider test, nothing was listening to the `autoDispose` provider, so Riverpod 3 disposed it during the 800 ms delay and the test failed with *"disposed during loading state"*. I keep it alive with `container.listen` like the second test does.
- `(_, __)` was changed to `(_, _)` because the analyzer reports `unnecessary_underscores`.
- Without `retry: (retryCount, error) => null` on `tickerProvider`, three tests fail (error without data, error after data, and the `FeedException` provider test), because Riverpod 3 would retry instead of exposing `AsyncError`.

## Checkpoint questions

**1. Which three subtypes make `AsyncValue` sealed, and what does the analyzer report when a switch expression misses one?**

`AsyncData`, `AsyncLoading` and `AsyncError`. If one is missing the analyzer reports a compile error, `non_exhaustive_switch_expression`: *"The type 'AsyncValue<List<Tick>>' isn't exhaustively matched by the switch cases since it doesn't match the pattern 'AsyncLoading<List<Tick>>()'."*

**2. When does `AsyncError.value` carry a non-null value, and when is it null?**

It is non-null when the provider already emitted data before the error, for example the ticks before the feed disconnects: Riverpod keeps the last value inside the error. It is null when the error happens before anything was emitted, for example a stream that fails on the first load (`Stream.error('boom')` in the widget test).

**3. What is the difference between `ref.refresh(provider)`, `ref.refresh(provider.future)` and `ref.invalidate(provider)`?**

`ref.refresh(provider)` throws the state away, rebuilds the provider right now and returns the new state (an `AsyncValue` that is loading and still holds the old value). `ref.refresh(provider.future)` does the same, but returns a `Future` of the next value, so you can `await` it until fresh data arrives; that is what `RefreshIndicator.onRefresh` needs. `ref.invalidate(provider)` only marks the provider as dirty and returns nothing; it rebuilds the next time it is read or while something is listening.

**4. Why does `AsyncValue(:final value?, isLoading: true)` need to sit above `AsyncData(:final value)`?**

Because a refresh after data can still be an `AsyncData`. In my test, after `ref.invalidate` the state was `AsyncData` with `isRefreshing = true`. If `AsyncData(:final value)` came first it would match that state too, and the loading arm with the progress bar would never be used. Arms are checked from top to bottom, so the more specific one must come first.

**5. Give one reason to prefer switch expressions over `.when(...)` for `AsyncValue`, and one situation where `.when` is still convenient.**

A switch expression can match on more than the state: the content (`value: []`, `[final only]`), whether old data exists (`:final value?`) and flags like `isLoading: true`, and the compiler checks that every case is covered. `.when` is still convenient for a quick three-way mapping where the default refresh behaviour is enough, because it has built-in options like `skipLoadingOnRefresh` and `skipLoadingOnReload` that keep showing the data during a refresh without writing extra arms.
