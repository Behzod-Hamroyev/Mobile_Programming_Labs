# Lab 10 notes - Teach It, Ship It

## Part 1 - Train and export the model

**Classes.** Six, exactly as they appear in `labels.txt`:

| # | Class | What it is |
| --- | --- | --- |
| 0 | Mug | a green printed mug |
| 1 | Bottle | a blue bottle |
| 2 | Keys | a bunch of keys with a car remote |
| 3 | Pen | a silver pen |
| 4 | Power Bank | a black power bank with a strap |
| 5 | Nothing | the empty background, no object |

**What does the model answer when it sees an object that belongs to none of your classes? How does the background class change that?**

It always answers, and it always answers with one of the classes it knows. The last layer is a softmax over exactly the classes it was trained on, so the numbers are forced to add up to 1: shown a shoe, the model does not have an "I do not know" output, it spreads the probability over the six labels and the nearest-looking one wins, often with a high percentage. A background class ("Nothing", an empty desk) gives that probability somewhere sensible to go, so an unknown object on the desk tends to land on the background class rather than stealing a confident score from Mug. It narrows the problem but does not solve it: the model still cannot say "this is something new", it can only say "this looks most like the class I call Nothing".

**Floating point versus Quantized: size, input type, and what the Dart code would have to do.**

The floating point file keeps the weights as 32-bit floats; the quantized file stores them as 8-bit integers, so it is roughly four times smaller and usually faster on a phone, at the cost of a little accuracy. The input type changes with it: the float model wants a `[1, 224, 224, 3]` tensor of floats normalised to -1..1, which is why the code divides by 127.5 and subtracts 1, while the quantized model wants raw `uint8` values 0..255 with no normalisation at all. The output changes the same way - float probabilities that already add up to 1, versus `uint8` scores that have to be divided by 255 before they mean anything. So supporting both means branching on the tensor type in `classify`, not just swapping the file.

## Part 2 - New project, assets and dependencies

**What is the difference between listing `assets/model/` and listing `assets/`? Which files would each one bundle?**

`assets/model/` bundles every file directly inside that one folder - here the `.tflite` and `labels.txt`. `assets/` bundles the files sitting directly in `assets/`, and **not** the ones in its subfolders: a directory entry in pubspec is not recursive, so listing `assets/` alone would ship nothing of the model and `Interpreter.fromAsset` would fail at start-up. Listing the deeper folder is also the honest thing to do: it says exactly which files go into the app instead of sweeping in whatever else ends up in `assets/` later.

**Why can `image` and `http` run in a plain Dart unit test while `tflite_flutter` and `image_picker` cannot?**

`image` is pure Dart and `http` talks to the network through `dart:io`, so both run in the plain Dart VM that `flutter test` uses. `tflite_flutter` and `image_picker` are plugins: the first binds to a native TensorFlow Lite C library through FFI, the second calls the Android or iOS camera and gallery through a platform channel. In a unit test there is no app process on the other side of the channel and no native library loaded, so the call fails with a `MissingPluginException` or a library-not-found error. That is why `parseLabels` is a plain top-level function with no model in sight - it is the part of the classifier that can be tested without a device.

## Part 3 - The classifier

**T13 - did the awkward case expose a bug?**

No, and the tests say why. `split('\n')` leaves a trailing `\r` on Windows line endings, but `line.trim()` removes it before anything else happens; the trailing blank line is dropped by the `isNotEmpty` check; and the regex `^\d+\s+` is anchored and requires whitespace after the digits, so it removes the index of `2 Car keys` and leaves `Car keys` with its space intact. A label like `0 3D glasses` survives for the same reason - only the leading index plus its whitespace is removed.

**T11 - how is the one classifier shared?**

Constructor injection, no state-management package. `main.dart` loads it once in `initState`, holds it in the root `State`, shows the Welcome screen as the loading state until it is ready, and passes the instance down to `RootScreen` and from there to the screens that need it. `close()` is called in `dispose()`. No screen calls `Classifier.load()`. The reason not to reach for Riverpod or Bloc here is that there is exactly one long-lived object and one list of results, and the lab's pubspec is checked for four specific packages - adding a fifth to own a single field would be noise.

**Where in the whole app is the number of classes written down? What would you have to edit after retraining with a seventh class?**

Nowhere. The count is `labels.length`, read from `labels.txt` at load, and the output tensor is built with `List<double>.filled(labels.length, 0)`, so the Result screen draws as many rows as the file has lines and the Model screen reports the same number. Retraining with a seventh class means replacing the two files in `assets/model/` - no Dart change at all. The only hard-coded number is the 224 input size, which is fixed by Teachable Machine's standard image model.

## Part 4 - Five screens, one design

**Design credit.** [Material 3 Design Kit](https://www.figma.com/community/file/1035203688168086460/material-3-design-kit) by Material Design (Google), Figma Community, CC BY 4.0. The same credit is shown in the app on the Welcome screen and on the Model screen. Reference frames: `docs/design-1.png` (the *App bars* page: top app bars, app bar for XR, bottom app bars) and `docs/design-2.png` (the *Cards* page: elevated, filled and outlined cards and their building blocks).

The theme in `lib/theme/app_theme.dart` takes the kit's tokens rather than its layouts: the baseline M3 colour scheme generated from the kit's primary `#6750A4`, the M3 type scale, 16 px corner radius on cards and buttons, 16 px page padding and 12 px gaps, plus component themes for the app bar, cards, buttons, chips, inputs and the navigation bar. Screens only read `Theme.of(context)` and `AppSpacing`; no colour or font size is written inside a screen file.

**Name two things in the Figma design that you changed or left out in Flutter, and why.**

1. **The bottom app bar became a navigation bar.** The *App bars* page shows the bottom app bar - a row of action icons with a floating action button - but the app has three top-level places (Recognise, History, Model), and in Material 3 that is the job of the navigation bar, not the bottom app bar, which is meant for actions on a single screen. So the bottom of the app uses `NavigationBar` with the kit's colours instead of copying that frame.
2. **The cards were simplified.** The kit's cards on the *Cards* page carry a header with an avatar and an overflow menu, a media area, supporting text and two action buttons. The app keeps the filled card - its surface colour, the 16 px corners and no elevation - but drops the avatar, the menu and the buttons: on History and on the "Most recent" card the whole card is the action (tapping it reopens the result), so separate buttons would be two ways of doing one thing, and the thumbnail takes the place of the media area. The XR app bar on the first frame was left out entirely, since this is a phone app, and of the top app bars only the small one is used.

**Does the Model screen read the labels from the classifier or from the file again?**

From the classifier. The `Classifier` already parsed `labels.txt` when it loaded, and it is the single instance the whole app shares, so reading the file a second time would mean a second source of truth that can disagree with the one the predictions are paired against. If the asset were somehow swapped at runtime, the screen would then show labels that do not match the numbers the model produces. Reading it from the instance guarantees the Model screen lists exactly the labels that index the output tensor.
