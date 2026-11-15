# Lab 9 notes - One Cart, Four Ways

## Part 1 - Setup and shared code

**Why is `CartLine` immutable with a `copyWith` instead of a mutable `qty` field? Which of the four styles would still "work" with mutation, and why is that a trap?**

Three of the four holders decide whether to notify by comparing the new state with the old one. `state = ...` in a `Notifier` and `emit(...)` in a `Cubit`/`Bloc` are skipped when the new value is `==` the current one, so if I mutate the line that is already in the state and hand the same object back, the comparison says "nothing changed" and the UI never rebuilds. The immutable line plus `copyWith` guarantees every change produces a new object.

Only the `setState` version would still work with a mutable `qty`, because `setState` compares nothing: it runs the closure and marks the element dirty, so `_lines[0].qty++` rebuilds just as well. That is exactly the trap - the mutable model looks correct in the style I write first, and silently breaks when the same model is reused in the other three. Mutation also breaks undo (T5): the history holds references to earlier states, and mutating a line in place rewrites the past snapshots too.

**Why does `CartBody` take callbacks rather than importing a provider or a bloc directly?**

Because it has to work under all four pages. If it called `ref.watch(cartProvider)` it would need a `ConsumerWidget` and a `ProviderScope` and would be useless to the cubit page; if it called `context.read<CartCubit>()` it would throw a `ProviderNotFoundException` in the setState and Riverpod pages. Taking data in and callbacks out keeps one widget for all four, keeps the comparison honest (the UI is identical, only the wiring differs), and lets the widget test pump it with plain closures and no container.

**Deviation from the sheet.** `flutter pub add --dev flutter_test` fails, because `flutter_test` is already a dev dependency from the SDK, so I only added `bloc_test` and `mocktail`. I also added `bloc_concurrency`, which Part 5 T4 needs for `droppable()`.
