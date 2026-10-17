# Lab 5 - Self-check answers

**1. What is the difference between `push` and `pushReplacement`?**

`push` puts the new screen on top of the stack, so the old screen is still there and the user can go back to it. `pushReplacement` removes the current screen and puts the new one in its place, so there is nothing to go back to. I used it in task 1.3: after Sign in the user lands on Home and the back arrow does not appear.

**2. Why should route names be kept in constants?**

If I write `'/settings'` as a string in many places, one typo like `'/setings'` compiles fine and only breaks when the button is pressed. With `AppRoutes.settings` the compiler catches typos, the IDE autocompletes the name, and if a route changes I only edit it in one place.

**3. How do you return a value from a screen, and what is received if the user presses the system back button?**

The second screen calls `Navigator.pop(context, value)`. The first screen waits for it with `final result = await Navigator.push<T>(...)`. If the user presses the system back button or the back arrow, the screen is popped without a value, so `result` is `null`. That is why in tasks 3.4, 3.5 and 4.5 I check `if (result != null)` before calling `setState`, so the old value is kept.

**4. What is the difference between `context.go` and `context.push` in go_router?**

`context.go` goes to a location and replaces the current stack with the one that matches that location, so after `go('/details')` there is no back arrow and `context.pop()` has nothing to pop. `context.push` adds the new screen on top of the current stack like `Navigator.push`, so the back arrow shows and `pop` returns to the previous screen.

**5. When is a path parameter better than `extra`?**

A path parameter is part of the URL, so it survives a page reload in the browser, can be bookmarked or shared as a link, and works with deep links. `extra` lives only in memory, so after a reload it is `null` and the screen that does `state.extra as Product` crashes. `extra` is fine for passing a whole object inside the app, but if the screen must work when opened directly, it is better to pass an id in the path and load the object by that id.

## Observations from the tasks

- **Task 1.2:** The system back button behaves exactly like `Navigator.pop`. On C it returns to B, on B it returns to A, and on A there is nothing left so the app is closed (on Android).
- **Task 4.5:** If the user returns from `/rate` with the back arrow, the result is `null`, so Home keeps showing the previous text (`Inception: not rated`, or the last rating that was saved).
- **Task 4.5 note:** `Navigator.pushNamed<int>` crashes when `/rate` is in the `routes` table, because the table always creates `MaterialPageRoute<dynamic>`. I built `/rate` in `onGenerateRoute` as `MaterialPageRoute<int>` so the types match.
- **Task 6.1:** After `go` the stack only contains Details, so there is no back arrow and `context.pop()` has nothing to pop. After `push` the stack is Home + Details, so the arrow is visible and `pop` works.
- **Task 6.3:** After a reload in the browser, `extra` is lost (it becomes `null`) because it is not part of the URL. A path parameter is safer because the id is in the URL and can be read again.
