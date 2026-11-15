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
