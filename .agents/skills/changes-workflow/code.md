# Writing code

These rules are for the code the task adds or changes. They aren't a reason to change other code. Where the repository does something differently, follow the repository.

## Every change

- Before you change code, find out why it's built the way it is. Ask if it's unclear.
- Solve the problem itself, not around it: no workarounds, hidden errors or special cases.
- Use the libraries and standards involved the way they're meant to be used.
- Make it work everywhere it can be used, not only in the case you tried. If that isn't possible, say so.
- Make the code behave the same way every time for the same input. When something must behave differently, give it its own setting or function. Don't add a condition that guesses what the user means.
- Build only what was asked. Propose anything extra separately.

## Clean code

- Give each function one job, and a name that says what that job is. The function does nothing else: `formatError` returns the text of an error, but doesn't print it.
- Name things after what they are in the product, and use the same word for the same thing everywhere. Avoid vague names, such as `data`, `handle` or `util`.
- Don't pass `true` or `false` to switch a function between two behaviors. Write two functions instead.
- Before you write new code, look for code that already does the job, and use it. Don't copy code: move it into one function that both places call.
- Don't add an abstraction or a dependency for something nobody asked for.
- Never hide an error. Report it, or pass it on to the caller.
- Write comments that explain why the code is the way it is. The code itself shows what it does.
- Remove unused code, commented-out code and debug output.

| Not | But |
|---|---|
| `process(page, true)` | `validatePage(page)` and `renderPage(page)` |
| `check()` prints a problem and returns `false` | `findBrokenLinks()` returns the broken links, and the caller adds them to the report |
| `if (path.includes(' '))` in two files | `isValidPagePath(path)`, in one module, used by both |
