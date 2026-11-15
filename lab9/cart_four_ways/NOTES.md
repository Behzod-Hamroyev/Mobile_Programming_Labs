# Lab 9 notes - One Cart, Four Ways

## Part 1 - Setup and shared code

**Why is `CartLine` immutable with a `copyWith` instead of a mutable `qty` field? Which of the four styles would still "work" with mutation, and why is that a trap?**

Three of the four holders decide whether to notify by comparing the new state with the old one. `state = ...` in a `Notifier` and `emit(...)` in a `Cubit`/`Bloc` are skipped when the new value is `==` the current one, so if I mutate the line that is already in the state and hand the same object back, the comparison says "nothing changed" and the UI never rebuilds. The immutable line plus `copyWith` guarantees every change produces a new object.

Only the `setState` version would still work with a mutable `qty`, because `setState` compares nothing: it runs the closure and marks the element dirty, so `_lines[0].qty++` rebuilds just as well. That is exactly the trap - the mutable model looks correct in the style I write first, and silently breaks when the same model is reused in the other three. Mutation also breaks undo (T5): the history holds references to earlier states, and mutating a line in place rewrites the past snapshots too.

**Why does `CartBody` take callbacks rather than importing a provider or a bloc directly?**

Because it has to work under all four pages. If it called `ref.watch(cartProvider)` it would need a `ConsumerWidget` and a `ProviderScope` and would be useless to the cubit page; if it called `context.read<CartCubit>()` it would throw a `ProviderNotFoundException` in the setState and Riverpod pages. Taking data in and callbacks out keeps one widget for all four, keeps the comparison honest (the UI is identical, only the wiring differs), and lets the widget test pump it with plain closures and no container.

**Deviation from the sheet.** `flutter pub add --dev flutter_test` fails, because `flutter_test` is already a dev dependency from the SDK, so I only added `bloc_test` and `mocktail`. I also added `bloc_concurrency`, which Part 5 T4 needs for `droppable()`.

## Part 2 - Baseline: setState

**T3 - why would storing `total` be a bug waiting to happen?**

It would be a second source of truth. Every path that changes the cart - add, stepper, coupon, undo, the clear after a successful checkout - would have to remember to recompute it, and the one path I forget shows a stale number on screen. Worse, the undo snapshots would each carry a `total` that may not match their own `lines`, and `==` would compare a derived field, so a wrong recompute could make a changed cart look unchanged and skip the rebuild. As a getter it cannot go out of sync: there is exactly one place where the arithmetic lives.

**T4 - what happens without `if (!mounted) return;`?**

The checkout takes 1.5 s, so the user can pop the page while it is in flight. When the future completes, the `State` object is already disposed: `setState` throws `setState() called after dispose()`, and `ScaffoldMessenger.of(context)` looks up an inherited widget through a defunct element, which also throws. The guard exists because after the page is gone there is nothing left to show the result on, so the right move is to drop it.

**After T4, how would a second page (say an order history) read the cart? What would you have to change?**

It cannot read it at all. `_state` and `_history` are private fields of the `State` object, they exist only while this page is mounted and they die with it. To share the cart I would have to lift it: move `CartState` into a `StatefulWidget` above both pages (at the `MaterialApp` level) and drill the state and the callbacks down through constructors, or wrap it in an `InheritedWidget`/`InheritedNotifier` so descendants can look it up. That is exactly what `ProviderScope` and `BlocProvider` do for free in the next three parts - with `setState` I would be hand-writing them.

**After T5, where does `_history` live, and what happens to it on hot restart versus hot reload?**

`_history` is a field on `_SetStateCartPageState`, so it lives on the heap for as long as that element stays mounted. Hot reload keeps `State` objects alive and only re-runs `build`, so the cart and the undo stack both survive a reload. Hot restart throws the isolate and the whole widget tree away, so a new `State` is created and both are empty. Popping the page has the same effect as a restart for this cart.

**Deviations.** T1 says to replace the delete icon with the stepper, so `CartBody` no longer takes `onRemove`; the `without` helper is still used by `changeQty` when the quantity reaches zero, and each state holder keeps its `remove`/`CartProductRemoved` API from the sheet's sample. `CartState` also carries a `history` field, which Parts 4 and 5 need; the setState and Riverpod versions keep their own private `_history` list as the sheet asks, so they leave that field empty. `history` is deliberately left out of `==` and `hashCode`: a change that only grows the history is not a change to the cart, and leaving it in would have broken the dropped-emit demonstration in Part 4.

## Part 3 - Riverpod: Notifier and NotifierProvider

**T2 - does `state = state.copyWith(coupon: code)` notify if the code is unchanged?**

Before overriding `==` it always notifies. `CartState` was a plain class, so it used identity equality and `copyWith` hands back a brand new instance every time, which is never identical to the old one. Applying `SAVE10` five times rebuilt the page five times for nothing.

With `==` and `hashCode` on `CartState` the assignment is compared with the current state and dropped when they are equal. Measured with `container.listen` + a counter: `add(keyboard)` then `applyCoupon('SAVE10')` twice gives exactly 2 notifications, so the second coupon produced none. My `_mutate` relies on the same comparison to avoid pushing a useless entry onto the undo stack.

**T3 - does the summary card rebuild when I type in the coupon field?**

In my version typing does not touch the state at all - the `TextEditingController` lives inside `CartBody` and the state only changes when Apply is pressed - so the interesting proof is an *invalid* coupon, which changes `couponError` but not a single derived number. Captured the `debugPrint` of `RiverpodSummaryCard` in a test: tapping Keyboard rebuilds it, applying `NOPE` does not rebuild it (while the page itself does rebuild, since it shows the error), applying `SAVE10` rebuilds it again.

**T4 - why is no `mounted` check needed?**

Because none of the three steps touch the widget tree. `checkout()` runs inside the notifier, which lives in the `ProviderContainer`, not in an element, so writing `state` after the page is popped is a plain field write to an object that is still alive. The side effects that *do* need a live tree - the `SnackBar` and the `MaterialBanner` - sit in `ref.listen` in the page, and Riverpod cancels that subscription when the `ConsumerWidget` is disposed, so there is no dead `BuildContext` to call them on. The only case that would need a guard is an `autoDispose` cart that gets disposed mid-checkout; then writing `state` throws and the equivalent of `mounted` is `ref.mounted`.

**T5 - `canUndoProvider`, and what happened to the history with `autoDispose`?**

The history is a private field of the notifier, so no provider can see it change; `canUndoProvider` has to `ref.watch(cartProvider)` (to be recomputed on every state change) and then `ref.read(cartProvider.notifier).canUndo`. Watching the state is the trick: the list itself is invisible, but every push to it happens together with a state change.

Then the experiment, run as a widget test that opens the page, adds two keyboards, pops and re-opens:

- `isAutoDispose: true` on `cartProvider` alone: the cart and the history **survived**. `canUndoProvider` is a normal provider that watches the cart, and a non-autoDispose listener keeps its dependency alive, so the notifier was never disposed. The derived provider I added in this very exercise defeated the autoDispose.
- `isAutoDispose: true` on both: after returning, the cart is empty and Undo is disabled. Nothing was left listening, so Riverpod disposed the notifier, and the history died with the instance because it is a field on it - `build()` ran again on a fresh `CartNotifier`.

I kept both providers non-autoDispose in the final code, so the Riverpod cart is the only one of the four that survives leaving the page.

**Name the three places you used `ref.read` and the two places you used `ref.watch`, and justify each.**

I ended up with four reads and four watches.

Reads: `ref.read(cartProvider.notifier)` in the page build, to get method handles - the notifier instance never changes, so subscribing to it would buy nothing; `ref.read(checkoutApiProvider)` inside `checkout()`, a one-off dependency lookup in a callback; `ref.read(cartProvider)` inside the `ref.listen` callback, to pull `orderId`/`checkoutError` at the moment the side effect runs; and `ref.read(cartProvider.notifier).canUndo` inside `canUndoProvider`, right after watching the state.

Watches: `ref.watch(cartProvider)` in the page, which must rebuild on lines, coupon error and status; `ref.watch(cartProvider.select(...))` in the summary card, to rebuild only on the derived numbers; `ref.watch(canUndoProvider)` for the Undo button; and `ref.watch(cartProvider)` inside `canUndoProvider`, which is what makes the invisible history observable.

**Why does the summary card rebuild less often than the setState version?**

In the setState page there is one `build` for the whole page, so every `setState` rebuilds the card too - including the ones that only set `couponError` or flip `status` to `submitting`. In Riverpod the card is its own subscriber: it watches a projection of the state, Riverpod compares the projection with the previous one and only marks that widget dirty when the four numbers actually differ.

**Deviations.** Riverpod 3 dropped the `.autoDispose` modifier on `NotifierProvider`; the equivalent is the `isAutoDispose: true` argument, which is what I used in the experiment. `select((s) => s.total)` from the sheet only gives the total, but the card shows four derived values, so I select a record `(itemCount, subtotal, discount, total)`; records have value equality, so the rebuild behaviour the exercise asks for is unchanged.

## Part 4 - Cubit: methods that emit

**T2 - the dropped emit.** `CartState` keeps the hand-written `==`/`hashCode` from Part 2 instead of `Equatable`, so `emit` can compare states. Listening to `cubit.stream` while calling `add(keyboard)`, `applyCoupon('SAVE10')`, `applyCoupon('SAVE10')` gives exactly 2 states, and the `onChange` log prints two lines, not three: the third `emit` carried a state equal to the current one and bloc dropped it before any listener saw it. The undo history also stayed at 2 entries, because `_mutate` returns early on an equal state instead of pushing one.

**T3.** `BlocSelector<CartCubit, CartState, (int, double, double, double)>` behaves like Riverpod's `select`: a captured `debugPrint` shows one rebuild when a Keyboard is added and none when an invalid coupon sets `couponError`. The sheet's `buildWhen: (p, c) => p.total != c.total` would do the same job here, since the other three numbers cannot change without the total changing.

**T4 - what does `emit` do after `close()`?**

`BlocProvider` closes the cubit when it is disposed, so leaving the page mid-checkout closes it while the 1.5 s future is still in flight. Emitting then throws a `StateError` ("Cannot emit new states after calling close"), which surfaces as an unhandled async error rather than a build error - the cubit does not know or care that the page is gone. `if (isClosed) return;` after the await is the cubit's version of `if (!mounted) return;`.

**T5 - a getter on the cubit is not observable.**

I tested this instead of assuming it. With `bool get canUndo => ...` on the cubit and the AppBar button reading `cart.canUndo` directly, the Undo button stayed **disabled** after adding a product: the `IconButton` sits in `appBar:`, outside the `BlocBuilder`, so nothing ever told it to rebuild and it kept the value it read on the first frame. With `canUndo` folded into `CartState` and the button wrapped in `BlocSelector<CartCubit, CartState, bool>`, the same tap enables it. That is why the cubit keeps its history in the state (`CartState.history`, with `canUndo` as a getter on it) rather than in a private field.

**What would break if you put `BlocProvider` inside `CartBody`?**

Three things. The cubit would be created *below* the page, so `context.read<CartCubit>()` in `CubitCartView` - the AppBar's undo button, the listener, the summary card - would throw `ProviderNotFoundException`, because a `BlocProvider` is only visible to its own subtree. Each `CartBody` would own a private cart, so two bodies on screen would hold two different carts, and the cubit would be closed whenever `CartBody` is disposed, dropping the cart on any rebuild that remounts it. And `CartBody` would have to import `flutter_bloc`, which kills the whole point of Part 1: the setState and Riverpod pages could no longer use it.

**Riverpod equivalent of each bloc API**

| flutter_bloc | Riverpod |
| --- | --- |
| `BlocProvider(create:)` | the top-level `NotifierProvider` declaration plus `ProviderScope`; scoping a separate instance to one subtree is a nested `ProviderScope` with `overrides` |
| `BlocBuilder` | `ref.watch(provider)` in a `ConsumerWidget` (or a `Consumer` builder) |
| `BlocListener` | `ref.listen(provider, (prev, next) {...})` |
| `context.read<T>()` | `ref.read(provider.notifier)` |
| `buildWhen` / `listenWhen` | `provider.select((s) => ...)` |
| `BlocObserver` | `ProviderObserver` on the `ProviderScope` |

## Part 5 - Bloc: events in, states out

**T2 - what extra information does the transition log give over the cubit's `onChange`?**

The event. The cubit log is `49.00 -> 98.00`; the bloc log for the same change is `CartQtyChanged -> 98.00`. Four different intentions in this cart produce states that look alike - adding a second keyboard, pressing `+`, undoing a removal - and `onChange` cannot tell them apart, because a cubit has no event to report. Captured from a real run of the page:

```
transition: CartProductAdded -> CartState(items: 1, total: 49.00, coupon: , couponError: , status: idle)
transition: CartQtyChanged -> CartState(items: 2, total: 98.00, coupon: , couponError: , status: idle)
transition: CartCouponApplied -> CartState(items: 2, total: 88.20, coupon: SAVE10, couponError: , status: idle)
transition: CartUndone -> CartState(items: 2, total: 98.00, coupon: , couponError: , status: idle)
```

**T4 - `droppable()` and three fast taps**

Tapping Checkout three times in one frame on the real page emits exactly one `submitting` and one `success`: the second and third `CartCheckoutRequested` are thrown away while the handler is still running, so the API is called once. A `blocTest` asserts the same thing without widgets.

With the cubit, nothing stops it. Three calls to `checkout()` start three overlapping futures and three `submit` calls - three charges - and the three terminal emits land one after another. The second `emit(submitting)` happens to be dropped because it equals the current state, so the UI would not even look wrong. My `CartBody` disables the button while `status == submitting`, which hides the problem in all four styles; `droppable()` is the only version where the protection lives with the state holder instead of depending on the UI.

**T5 - which events are undoable?**

`isUndoable(CartEvent)` is an exhaustive switch over the sealed type: `CartProductAdded`, `CartProductRemoved`, `CartQtyChanged` and `CartCouponApplied` push the current state onto `CartState.history`; `CartCheckoutRequested` and `CartUndone` do not. Checkout is excluded because status changes are not cart edits (and a successful order clears the history anyway - resurrecting a submitted cart with Undo would be wrong), and `CartUndone` is excluded because undoing an undo would be a redo, which the sheet does not ask for. The compiler is what makes this safe: adding a seventh event without deciding its undo behaviour does not compile.

**When is the event layer worth its boilerplate?**

Worth it for checkout. `transformer: droppable()` is one line and gets duplicate-tap protection that the other three styles can only get with a hand-written guard, and the transition log names `CartCheckoutRequested`, which is exactly the kind of thing you want in a bug report about a double charge.

Pure overhead for the quantity stepper. `CartQtyChanged` + its handler + `add(CartQtyChanged(id, delta))` is three places to edit for what the cubit says in one method with one caller, no logging value and no transformer. Across the lab the bloc cost 189 lines against the cubit's 146 for identical behaviour.

**Which of the four styles can drop duplicate taps declaratively, and how would you do it in the others?**

Only Bloc, with `transformer: droppable()` (from `bloc_concurrency`; the same slot also offers `restartable`, `concurrent` and `debounce`). In the Cubit, Riverpod notifier and setState page the equivalent is a hand-written guard as the first line of `checkout()`: `if (state.status == CheckoutStatus.submitting) return;`. That works, but it is one more invariant to remember in each method rather than a property of the handler, and nothing stops a second call path from forgetting it.

**Deviation.** `BlocObserver` is abstract in bloc 9, so `CartObserver` in `main.dart` subclasses it and overrides `onTransition`. The log prints `transition.event.runtimeType` rather than the event instance, because the event classes have no `toString` and the default one would print `Instance of 'CartProductAdded'`.

## Checkpoint questions

**1. For each of the four styles, where does the state live and when does it die?**

- **setState**: in the `_SetStateCartPageState` object. It dies when the page is popped, and on hot restart; it survives hot reload.
- **Riverpod**: in the `CartNotifier` held by the `ProviderContainer` of the root `ProviderScope`. It lives for the life of the app, because I kept the provider non-autoDispose; with `isAutoDispose: true` on it *and* on everything watching it, it dies as soon as the last listener goes away.
- **Cubit**: in the `CartCubit` instance created by `BlocProvider`. It dies when that provider is disposed - popping the page - and `close()` is called on it.
- **Bloc**: the same as the cubit, in the `CartBloc` owned by `BlocProvider`, closed when the page is popped. Moving the `BlocProvider` above `MaterialApp` would make either of them app-wide.

**2. What is the single public mutation API in `Notifier`, `Cubit` and `Bloc`? Which style has none?**

`Bloc` is the only one with a single public entry point: `add(event)`. Everything else - which lines, which coupon, which status - is decided inside the bloc. In `Notifier` the mutation is the `state` setter and in `Cubit` it is `emit`, but both are protected: they can only be called from inside the class, so what the outside world sees is a *set* of public methods (`add`, `changeQty`, `applyCoupon`, `undo`, `checkout`), not one API. `setState` has none at all: it is a notification, not a mutation API. Any code inside the `State` can assign any field, and `setState` only promises a rebuild - which is why it is the only style where a mutable `CartLine` would appear to work.

**3. Map `ref.watch` / `ref.read` / `ref.listen` to `BlocBuilder` / `context.read` / `BlocListener`. Where does `setState` fit?**

`ref.watch` ↔ `BlocBuilder` (subscribe and rebuild), `ref.read` ↔ `context.read` (one-off lookup, for callbacks), `ref.listen` ↔ `BlocListener` (side effects without building), and `select` ↔ `buildWhen`/`BlocSelector`/`listenWhen`.

`setState` is not on this list, because it is on the other side of the fence: it is the *publishing* half, closer to `state =` and `emit` than to any of the three. There is no subscription in the setState page at all - the widget that owns the data is the widget that rebuilds, so "subscribing" is implicit and the only way to share the data with another widget is to pass it down the constructor by hand.

**4. Why do Riverpod, Cubit and Bloc all skip notifying when the new state `==` the old one, and what two things must you do to `CartState`?**

Because notifying is expensive and visible: every notification rebuilds widgets, runs listeners and, in bloc, puts another entry in the stream and the observer log. Deduplicating on `==` means a no-op write - applying `SAVE10` twice - costs nothing. The two things `CartState` needs are an `operator ==` that compares the fields by value and a matching `hashCode`; and because `lines` is a `List`, the `==` has to compare it element-wise (`listEquals` plus `==` on `CartLine`), otherwise two equal carts in different list instances still count as different. Without both, the class falls back to identity equality, `copyWith` always produces a new instance, and the deduplication never fires.

**5. After the `await` in checkout, what guard did each style need, and why do they differ?**

- **setState**: `if (!mounted) return;` - the `State` may already be disposed, and both `setState` and `ScaffoldMessenger.of(context)` throw on a dead element.
- **Riverpod**: nothing. The notifier lives in the container, not in the tree, so writing `state` is always legal, and the `ref.listen` that shows the snackbar is cancelled with the widget. (`ref.mounted` would be the guard if the provider were autoDispose.)
- **Cubit**: `if (isClosed) return;` - `BlocProvider` calls `close()` when the page is disposed, and `emit` after `close` throws a `StateError`.
- **Bloc**: `if (emit.isDone) return;` - the `emit` handed to a handler is scoped to that handler, so it is finished when the handler returns or the bloc closes, which is a tighter window than the bloc's own lifetime.

They differ because the thing that can die is different in each style: a widget element, nothing, the state holder, or a single event handler.

## Comparison table

Lines counted with `wc -l` on the files each style owns; the shared model (125), service (14), dumb UI (110) and summary card (40) are not counted, since all four reuse them unchanged.

| Style | Lines for T1-T5 | Test lines | Files | Strength | Weakness |
| --- | --- | --- | --- | --- | --- |
| setState | 101 | 21 | 1 | Nothing to learn and nothing to wire: state, mutation and UI sit in one file, and it is the only style with no dependency | The cart cannot leave the page - no other widget can read or change it - and the test has to pump widgets and hunt for them to assert on cart logic |
| Riverpod | 137 | 42 | 2 | Finest-grained subscriptions (`select` on a derived record) and the only style that is testable with no widgets and no `BuildContext` at all | The lifetime is implicit: a single non-autoDispose watcher silently keeps the whole cart alive, which is what defeated my `autoDispose` experiment |
| Cubit | 146 | 54 | 2 | Same shape as the notifier but with an explicit owner in the tree, so scope is visible in the widget code; `blocTest` asserts the emitted sequence | State that is not in `CartState` is invisible to the UI - a getter on the cubit left my Undo button permanently disabled |
| Bloc | 189 (+11 for the observer) | 72 | 3 | Every change is traceable to a named event, and concurrency is declarative (`droppable()` on one handler) | Three edits for one feature, and an event class per intention: for the stepper and the coupon it buys nothing over the cubit |
