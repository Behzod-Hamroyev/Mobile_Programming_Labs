# Lab 12 notes - Fetch, Remember, Store

**Tags.** Part 1 is tagged `lab12-p1-setup` instead of `p1-setup`, because `p1-setup` already exists in this repository from Lab 6 and a tag can only point at one commit. Parts 2-5 use the names from the sheet: `p2-api`, `p3-cubit`, `p4-prefs`, `p5-sqlite`.

## Part 1 - Setup and your first request

**Run `peek.dart` twice. Are the three people the same? Remove `seed` and run it twice more. What changed, and why does a seed matter for paging and for tests?**

With `seed=lab12` both runs printed exactly the same three people: Douglas, Ibralina and ایلیا, each with an `int` postcode, and `info` was `{seed: lab12, results: 3, page: 1, version: 1.4}` both times. Without the seed every run was a new random set (Deniz, Svetislav, محیا, then Gaël, Elias, Adela), and `info.seed` changed to a random value the server picked (`ee3a29ea3b181bd3`, then `c08c1a5331265c99`). The seed is what turns "some random people" into a list with a fixed order. For paging that is essential: page 2 only continues page 1 if both come from the same seed; without one, page 2 is just another random batch and Load more could show the same person twice. For tests it means a saved fixture stays meaningful - the same request always describes the same people, so a test can expect a name.

**In `people.json`, find an object nested two levels deep, a number that is sent as a string, and a value you could use as a unique id for a person.**

- Nested two levels deep: `location.street` (`{"number": 3167, "name": "W 6th St"}`) - and the same for `location.coordinates` and `location.timezone`.
- A number sent as a string: `location.coordinates.latitude` is `"87.3217"` and `longitude` is `"-113.9607"`, in quotes.
- A unique id: `login.uuid`. The `id` object is not usable: its `value` is a national id number for some countries and `null` for others - the third person in the fixture has `{"name": "", "value": null}`.

**Request `results=20` with `nat=us,gb,nl` and print the `runtimeType` of every `postcode`. Which types do you see?**

Both. With seed `lab12`: all 5 US people had an `int` postcode (`42973`), and all 4 NL and 11 GB people had a `String` (`'7032 UG'`, `'I8O 2PS'`). So the same key changes type depending on the country, which is why the model reads it with `toString()`.

**Add `gender=female` to the seeded request. Is the filter respected together with a seed?**

No. With `seed=lab12&gender=female` the server returned the same ten people as without the filter - Douglas, Ibralina, ایلیا, Kenan, Morgane… - six women and four men in the same order. The seed decides the whole result and the gender filter is silently ignored; `info` does not mention it either. The app therefore does not offer a gender filter.

**Look at `info`. There is no `total`. What does that mean for a Load more button?**

`info` only has `seed`, `results`, `page` and `version`. The API generates people on demand, so there is no last page: page 2, page 50 and page 5000 all exist for any seed. A Load more button can never know it has reached the end, so it never disables itself - the app shows how many people are on screen instead of "x of y", and it is up to the user to stop.

## Part 2 - Models and the API service

**`coordinates.latitude` arrives as `"-69.8246"`. What happens with `as double`? What is the right call?**

It compiles, and then crashes at runtime the first time a person is parsed: `type 'String' is not a subtype of type 'double' in type cast`. `as` only tells the compiler what type to expect, it never converts anything - and the value really is a `String`, because the API puts the coordinates in quotes. The right call is to parse it: `double.parse(coordinates['latitude'].toString())`. Going through `toString()` first, as with the postcode, also keeps working if the API ever starts sending a real number.

**The response also contains `login.password` and its hashes. Your model ignores them. Why is ignoring every key you do not need the right default?**

Every key the model reads is a promise that the key exists and has that type; every key it ignores can be renamed, removed or change type without breaking the app. So reading only what the screens use keeps the model small and the number of ways it can crash small. With a password and its `md5`/`sha1`/`sha256` hashes there is a second reason: data the app never keeps cannot end up in the database, in a log or in a crash report, and it is safer never to hold credentials at all than to promise to handle them carefully. The `inc` parameter goes one step further and stops most unused fields from being sent at all; `login` is still requested only because the `uuid` lives inside it.

## Part 3 - A Cubit for the people list

**Retry keeps the seed and pull to refresh changes it. Why is that the right behaviour for each?**

They answer different requests. Retry means "the last request failed, do it again": the user still wants the list they asked for, so it has to be the same seed - with a new one, a retry after a dropped connection would silently swap the whole list for strangers. Pull to refresh means "show me someone new": with the same seed the server would return exactly the same people, so the gesture would appear to do nothing. A widget test confirmed both: the refresh asked for a new seed (`1796011864346`, page 1), that request failed, and Retry sent `1796011864346` again rather than `lab12` or a third seed. Load more keeps the seed for the same reason as Retry - page 2 only continues page 1 under the seed that produced it.

**Lab 11 needed a second request for details and this lab does not. What in the two APIs explains the difference?**

DummyJSON, the API from Lab 11, stores its users and can return a single one by id (`/users/{id}`), so a list can carry a few fields and the details screen can ask for the rest. randomuser.me cannot: it stores nothing and generates people from the seed, so there is no endpoint for "the person with this uuid". Everything the app will ever know about a person arrives in the list response, which is why `Person` holds all of it and the details screen just receives the object that was tapped - and why Part 5 has to save favourites whole instead of keeping only their ids.
