# Lab 12 notes - Fetch, Remember, Store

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
