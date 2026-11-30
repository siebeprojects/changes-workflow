# Writing code

These rules are for the code the task adds or changes. They aren't a reason to change other code. Where the repository does something differently, follow the repository.

- Solve the problem itself, not around it: no workarounds, hidden errors or special cases. Make it work everywhere it can be used, not only in the case you tried. If that isn't possible, say so.
- Make the code behave the same way every time for the same input. When something must behave differently, give it its own setting or function. Don't add a condition that guesses what the user means.
- Build only what was asked: no extra features, abstractions or dependencies. Propose anything extra separately.
- Don't pass `true` or `false` to switch a function between two behaviors. Write two functions instead.
- Before you write new code, look for code that already does the job, and use it. Don't copy code: move it into one function that both places call.
- Name things with the words of the spec.
- Write comments that explain why the code is the way it is. The code itself shows what it does.

| Not | But |
|---|---|
| `process(page, true)` | `validatePage(page)` and `renderPage(page)` |
| `check()` prints a problem and returns `false` | `findBrokenLinks()` returns the broken links, and the caller adds them to the report |
| `if (path.includes(' '))` in two files | `isValidPagePath(path)`, in one module, used by both |
