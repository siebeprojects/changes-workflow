# changes-workflow

A small, spec-first workflow for building software with AI agents: think first, build small. Each change gets a few short documents, and agents plan, build and review from them.

## Flow

A change moves through the steps in order. Each document is approved before the next step starts, so no code is written before every document is approved.

```
proposal.md / problem.md   why we want it, or what goes wrong and its cause
  │
  ▼
spec.md                    acceptance criteria and requirements
  │
  ▼
plan.md                    what must exist, and the decisions
  │
  ▼
qa.md + tasks.md           how it's verified, and the tasks, per repository
  │
  ▼
build                      one task at a time, each one approved before it's built
  │
  ▼
test                       every check in qa.md, results in the pull request
  │
  ▼
review                     findings go back to build
  │
  ▼
sign-off                   no findings left
```

## How it works

All documents of a change live in one folder in the store, with a subfolder for each repository where it's built:

```
changes/feat-short-name/
├── proposal.md     a change or something new, and why we want it
├── problem.md      what goes wrong, how to reproduce it, and its cause
├── spec.md         acceptance criteria and requirements
├── plan.md         what must exist, and the decisions
└── web-app/
    ├── qa.md       how it's verified in web-app
    └── tasks.md    the steps to build it in web-app, in order, one at a time
```

The store is a repository of its own, or a code repository that is its own store. Only the change folders are committed there. Code repositories hold only code.

Each repository, the store too, gets the ways of working locally, never committed:

```
.changes-workflow/
├── config.yml      where the store is, and this repository's name in it
└── templates/      the document templates
.agents/skills/changes-workflow/    the skill with all the rules, linked from .claude/skills/ for Claude Code
AGENTS.md                           a short block that points agents to the skill
```

```yaml
store: "../my-changes-store/changes"
repository: "web-app"
```

Start your agent in the repository you work on, and name the change. It reads the change from the store, and its own `qa.md` and `tasks.md` from the subfolder with its name. Check out the change's branch in the store first.

Not every change needs change documents. A small change, such as a one-line fix, can go straight to a branch and a pull request.

## Installing

```bash
./install.sh --repo /path/to/web-app --store /path/to/my-changes-store    # a repository that uses a store
./install.sh --repo /path/to/repo                                         # a repository that is its own store
```

With `--store`, the store is set up as its own store too, so an agent can also work in the store. That install is local and excluded as well: only the change folders are committed there.

Run it again to update.

## What the script does

- Writes `.changes-workflow/config.yml`, with `repository:` set to the folder name, and copies the templates to `.changes-workflow/templates/`.
- Copies the skill, and links it from `.claude/skills/`.
- Adds the pointer block to `AGENTS.md`, or creates `AGENTS.md` with only that block, and makes `CLAUDE.md` import `AGENTS.md`. The rest of these files is kept.
- Gives Claude Code access to a separate store through `.claude/settings.local.json`, and sets up that store as its own store, the same as `--repo <store>`.
- Excludes everything it installs in `.git/info/exclude`. In an `AGENTS.md` or `CLAUDE.md` the repository already commits, only the pointer block and the import line end up in git.
- Overwrites the files it owns, without asking or keeping backups: `config.yml`, the skill and the templates. Make lasting changes to them in this repository, not in an installed copy.

## Tests

```bash
tests/install.sh
```

Runs the installer in throwaway repositories and checks the result.
