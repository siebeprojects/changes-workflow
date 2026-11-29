# Writing tests

Tests prove that the change works, and keep proving it when the code changes later. These rules are for the tests the task adds. Use the repository's test framework and layout, and write the kinds of tests that `qa.md` names.

## Functional tests: does the feature work?

Use the program the way a user does, and check what the user gets, such as the output, the written files or the answer. Know nothing about the code inside, so the test keeps passing when that code is rewritten. Write one for each acceptance criterion in this repository's `qa.md`.

## Unit tests: does this code keep its promise?

Call one exported function or module, and check what it returns. Test the rules and edge cases here, where they're quick to reach, such as an empty input or a limit. Don't test private functions, so the test breaks only when the promise changes.

Test each case at one level: the acceptance criteria with functional tests, the many cases of one rule with unit tests.

| Functional test | Unit test |
|---|---|
| Build a test site with a link to a missing page, and check that the build stops and prints the file and line. | `findBrokenLinks` with a link to `/Guide` and a page `/guide` returns no broken links. |

## Every test

- It checks one behavior, and its name says which: "a site with errors stops the build and lists every problem once", not "errors test".
- It sets up, does one thing, and checks the result.
- It runs on its own, in any order, and removes what it created.
- It waits for a sign, such as a printed line or a written file, with a timeout. It never waits a fixed time.
- For a fix, it follows the steps to reproduce, and fails without the fix.
- When it fails only sometimes, find the cause. Don't retry it.
