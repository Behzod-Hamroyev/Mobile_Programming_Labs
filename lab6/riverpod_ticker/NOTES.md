# Lab 6 notes - Real-Time Data Ticker with AsyncValue

## Part 2 - Model and stream provider

**Why is the feed behind its own `Provider` instead of being constructed inside `tickerProvider`?**

So it can be replaced. Tests and the error demo override `tickFeedProvider` with a different `TickFeed` (fewer symbols, `failAfter`) without touching `tickerProvider`. It also keeps one responsibility per provider: one builds the service, the other turns it into a stream. Because `tickerProvider` uses `ref.watch(tickFeedProvider)`, when the feed changes the stream is rebuilt automatically.

**What does `autoDispose` do when the user navigates away mid-stream?**

When nothing listens to `tickerProvider` any more, Riverpod disposes it: the stream subscription is cancelled, the feed stops producing ticks and the state is thrown away. If the user comes back, the provider starts from scratch, so they see the loading state again.

**What `AsyncValue` does `tickerProvider` hold during the 800 ms delay, and what is `hasValue` at that moment?**

It holds `AsyncLoading<List<Tick>>()` and `hasValue` is `false`, because nothing has been emitted yet.

Checkpoint: with the temporary `ref.listen` the console printed a stream of `AsyncData<List<Tick>>` every 500 ms. The first `AsyncLoading` is not printed by `ref.listen`, because the listener is only called on changes, not for the initial value (in Riverpod 3 `WidgetRef.listen` has no `fireImmediately`). Reading the provider right after the first frame gives `AsyncLoading<List<Tick>>()` with `hasValue = false`.
