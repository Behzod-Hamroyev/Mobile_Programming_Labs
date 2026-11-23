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

## Part 5 - Three sources, one result

All three sources end in the same place. `ImageSources` (`lib/services/image_sources.dart`) only decides how the bytes arrive - `fromCamera`, `fromGallery` and `fromUrl` each return a `Uint8List` - and `HomeScreen._run` is the single path after that: bytes, then `classify`, then a `Classification` added to `HistoryStore`, then `ResultScreen`. A cancelled camera or gallery returns `null` and `_run` simply stops, with no message. `fromUrl` only accepts a status 200 with a `content-type` starting with `image/`, and turns a bad address, a web page, no network and a 15 s timeout into four different readable messages. History entries keep the bytes and the predictions, so tapping one reopens the Result screen without running the model again.

**The same object scored differently from the camera and from a downloaded picture. Give two reasons that come from your training data rather than from your code.**

1. **Every training sample was taken in one place.** All six classes were recorded with the laptop webcam inside the same white box, under the same light, from roughly the same distance. The model has never seen a mug on a wooden table, in daylight or against a busy background, so part of what it learned as "Mug" is really "white box, grey shadows, webcam colours". A downloaded picture changes all of that at once, while a phone photo of the same mug at least keeps the object identical.
2. **It learned one instance, not a category.** "Mug" is one green printed mug, "Pen" is one silver pen, and in every object sample the same hand is holding it. A picture downloaded from the internet is a different mug with a different shape, colour and print, and usually no hand in it, so the features the model leans on are simply absent. The webcam frames were also low resolution and slightly blurred, while downloaded photos are sharp, so even the texture statistics differ from anything in training.

**`classify` runs on the UI thread. How long does it take on your phone, and what does the user see during that time?**

Measured with `Stopwatch` around `classify` on a Pixel 8a, in a debug build, for the 224 × 224 sample: 297, 313 and 335 ms over three cold starts. A camera or gallery picture is up to 1024 px wide, so it adds the cost of decoding and resizing a larger image on top of that, and the Result screen shows the measured time for every real picture. A release build runs Dart ahead-of-time compiled and is noticeably faster.

During that time the app is frozen. `classify` is synchronous, so the frame that would show the "Recognising…" card never gets drawn until it returns: the overlay from the previous step ("Opening…" or "Downloading…") stays on screen, its spinner stops turning, and taps are not processed. A third of a second is short enough to pass for a pause, but it is exactly the case `IsolateInterpreter` exists for.

## Checkpoint questions

**1. Trace one photo from the shutter button to the percentage on screen: name every transformation of the data and the file where it happens.**

1. The system camera takes the photo and `image_picker` scales it to at most 1024 px wide and saves it as a JPEG file - `ImageSources.fromCamera` in `lib/services/image_sources.dart`.
2. `readAsBytes()` turns the file into a `Uint8List` of compressed JPEG bytes - same method; no file path leaves this class.
3. `HomeScreen._run` (`lib/screens/home_screen.dart`) passes the bytes to `classify` and times it with a `Stopwatch`.
4. In `Classifier.classify` (`lib/services/classifier.dart`): `img.decodeImage` decodes the JPEG into pixels; `bakeOrientation` applies the EXIF rotation; `copyResizeCropSquare` crops the centre square and scales it to 224 × 224.
5. Each pixel's R, G and B are mapped from 0..255 to -1..1 with `value / 127.5 - 1`, building the `[1, 224, 224, 3]` float input tensor.
6. `_interpreter.run` executes the network; the output is a `[1, 6]` tensor of softmax probabilities that add up to 1.
7. Index `i` of the output is paired with line `i` of `labels.txt` into `Prediction` objects, then the list is sorted highest first.
8. The predictions, the original bytes, the source and the elapsed time become a `Classification` (`lib/models/classification.dart`), which is added to `HistoryStore`.
9. `ResultScreen` (`lib/screens/result_screen.dart`) shows the original bytes with `Image.memory` and one `PredictionRow` per label, where `Prediction.percent` turns `0.864` into `86.4 %` with `(confidence * 100).toStringAsFixed(1)`.

**2. Which three lines of `pubspec.yaml` would break the app if deleted, and what would the error be in each case?**

- `- assets/model/` (with its `assets:` key): the files are no longer bundled, `Interpreter.fromAsset` cannot open the model, and the Welcome screen shows "Model not found at assets/model/model_unquant.tflite". It still compiles - this one only breaks at runtime.
- `tflite_flutter: ^0.12.1`: compile error in `classifier.dart` - `Target of URI doesn't exist: 'package:tflite_flutter/tflite_flutter.dart'`, followed by `Undefined class 'Interpreter'`.
- `image_picker: ^1.2.4`: compile error in `image_sources.dart` - the `image_picker` import cannot be found and `ImagePicker` is undefined, so the camera and gallery buttons have nothing to call. (`image` and `http` fail the same way in `classifier.dart` and `image_sources.dart`.)

**3. Why must the pre-processing in Flutter match what Teachable Machine did during training? Name the two things that have to match.**

Because the network only knows the kind of input it was trained on; it has no way to tell that a picture arrived in a different form, it just computes confident numbers from whatever it is given. The two things are:

1. **The geometry** - a centre-cropped square scaled to 224 × 224, upright. A stretched rectangle or a photo lying on its side (no `bakeOrientation`) shows the model shapes it never saw.
2. **The value range** - each RGB channel normalised to -1..1 with `value / 127.5 - 1`. Feeding 0..255, or 0..1 with `/ 255`, still runs without any error but shifts every input far from the training distribution, which is why it produces confident nonsense instead of a crash.

**4. Your model is 97 % sure that a shoe is a mug. Is that a bug? What does a percentage from this model mean, and what does it not mean?**

It is not a bug; it is what this kind of model does. The last layer is a softmax over exactly six classes, so the six numbers must add up to 100 %. 97 % means: "out of Mug, Bottle, Keys, Pen, Power Bank and Nothing, this picture resembles Mug far more than the other five." It does **not** mean "there is a 97 % chance this is a mug", because "shoe" was never an option - the model cannot answer "none of these". The number is a relative score among the classes it knows, not a calibrated probability about the real world. That is why the background class matters, and why a threshold on its own would not fix this: a shoe can look much more like a mug than like an empty box.

**5. What stays on the device and what leaves it in this app? Compare with sending the photo to a cloud vision API.**

Everything about recognition stays on the phone: the model and labels are bundled in the APK, the camera and gallery pictures never leave memory, inference runs locally with TensorFlow Lite, and the history lives only in the running app. The only network traffic is the Download source, and it goes the other way - the app sends an HTTP request for an address the user typed and receives an image; nothing about the user's own photos is uploaded. With a cloud vision API every picture would be uploaded to someone else's server, where it may be logged or kept, it would need a connection and add a round trip of latency, and it would usually cost money per request. In exchange the cloud model would be far larger and more general - it would recognise the shoe as a shoe - whereas this model only knows six things, but it knows them offline, instantly and privately.
