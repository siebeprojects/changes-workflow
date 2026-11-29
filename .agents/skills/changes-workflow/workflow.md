# Workflow

Each step starts only when the step before it is approved. If an approved document has to change, stop and ask. Ask before you create a branch, and don't commit without permission.

## 1. Specify

Work in the store, on the branch with the change's name. Write no code. Ask for the type, short name and goal if they're missing.

Write the documents as [writing.md](writing.md) says, and get each one approved before the next. Which documents depends on the type.

### A proposal: feat, refactor, perf, test, docs or chore

We want something new or different. Start from the `proposal.md` template.

1. `proposal.md`: why the change is worth doing, and what it is.
2. `spec.md`: what the system must do when the change is done.

### A problem: fix

Something goes wrong, such as a bug or a defect. Start from the `problem.md` template, and from the symptoms, not from the code. You may run the program and read the code in the repositories, but change nothing there.

1. `problem.md`:
   - Reproduce the problem, and write down the steps you followed and what you saw. If you can't reproduce it, stop and say so.
   - Find the cause in the code, and check that it explains every symptom you saw. If it explains only some of them, keep looking. If you can't find it, write down what you checked, and stop: without a cause, there's nothing to fix.
   - Judge the severity and priority from the symptoms and the cause.
2. `spec.md`: how the system must work when the problem is fixed.

## 2. Technical plan

Work in the store. Write these documents as [writing.md](writing.md) says, and get each one approved before the next:

1. `plan.md`: what must exist, and the decisions. Choose the solution as [code.md](code.md) says. Every repository the plan names needs `.changes-workflow/config.yml`. If one doesn't have it, stop.
2. `qa.md` and `tasks.md` for each repository, in `<change>/<repository>/`. Plan the tests as [testing.md](testing.md) says.

## 3. Build

Work in the repository you were started in, on its branch with the change's name. Build one task at a time:

1. Read the change (`proposal.md` or `problem.md`, `spec.md`, `plan.md`) and this repository's `qa.md` and `tasks.md`.
2. Check that all documents are approved. If they aren't, or you're unsure, ask, and build nothing.
3. Take the given task, or the next open one. Look at the existing code, explain the change you'll make, and wait for approval.
4. Build only that task, as `plan.md` designs it and as [code.md](code.md) and [testing.md](testing.md) say. It may use and extend what earlier tasks built, but build nothing that a later task has to replace. For a problem, fix the cause that `problem.md` names.
5. Run the new tests and all existing tests. Report a test as passed only if it ran.
6. Tick the task off in `tasks.md` in the store. Report the changed files, the test results and open issues.

If the task can't be built correctly within the approved plan, stop and propose a change to the plan.

## 4. Test

When every task is built, run every check in `qa.md`. Ask before you open the pull request. In it:

- Put the results under Tests, and say which checks didn't run, and why.
- Report deviations from the plan, and remaining risks.
- Name this repository's folder of the change as plain text, such as `my-changes-store/changes/feat-short-name/web-app`.

## 5. Review

Review preferably as someone who didn't build the change. Read all its documents, and the code on its branch in each repository. Check:

- **Coverage:** every functional requirement has its plan entries and tasks, and every task is ticked off and built. Every acceptance criterion has a check in `qa.md` that ran, with its result in the pull request.
- **Plan:** the code does what the spec and plan say, and nothing more. Decisions are followed, and deviations were approved.
- **Code:** what the change adds or changes follows [code.md](code.md). Report a problem in existing code only when the change makes it worse.
- **Tests:** they follow [testing.md](testing.md), and they pass.
- **Documents:** they follow [writing.md](writing.md), and affected docs and examples are updated.

List each finding with its place (file and line, or document and ID), what's wrong and why, most important first. Or say there are none. Fix nothing.

## 6. Sign-off

The change is signed off when the review has no findings left. Findings go back to Build, and are reviewed again.
