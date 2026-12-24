---
name: TODO.org Tasks
description: Add, update, and maintain task entries in the repository's TODO.org org-mode file. Use when recording, updating, reviewing, or completing any TODO.org task.
---

# Managing tasks in TODO.org

## Task file location

The task file lives in the Git common directory, so every branch and every worktree of a clone shares one file. Resolve it from the current directory:

```sh
TODO="$(git rev-parse --path-format=absolute --git-common-dir)/TODO.org"
```

Use the absolute form `--path-format=absolute`. A bare `--git-common-dir` prints a path relative to the current directory, which is wrong from subdirectories and linked worktrees. Run the command inside a Git repository. If it fails, stop and report it.

The file is untracked and protected from `git clean`. Never commit it and never copy it into the working tree.

Migration from the old layout: if a repository-root `TODO.org` exists and the common-dir `TODO.org` does not, move the root file to the common-dir path once, then continue. If both files exist, stop and ask the user which one to keep or how to merge them. Never overwrite an existing common-dir file.

- Append new entries; never rewrite or reorder unrelated entries.
- Leave the file's `#+TITLE` and `#+STARTUP` header intact.
- This is org-mode: use `*` headings, `:PROPERTIES:` drawers, and `- [ ]` checkboxes. Do not use Markdown syntax in the file.
- Existing entries are not rewritten to match the current format.

## Recording policy

- A small tweak has a single obvious intent, is mechanical, adds no new behavior, API, config, or design decision, and can be verified in the same turn with one check. File count does not decide this; symbol renames and wording passes are examples. Small tweaks leave no TODO.org entry at all unless the user explicitly asks to record them.
- Automatically record every non-trivial inbound request for a repository change. Decide autonomously whether a request is a small tweak; do not ask the user just to classify it. Update an existing open task that covers the request instead of adding a duplicate.
- Fast path: for tracked work completed and verified in the same turn, write nothing until checks pass, then append one `DONE` entry. If the turn ends before verification or the work grows beyond one turn, append or keep an open `TODO` entry with the current state.
- When the user explicitly asks to record an already-finished tweak, append it as `DONE` if verified; otherwise append an open `TODO` entry.
- In Plan mode, do not record small tweaks unless asked; record non-trivial future work as an open `TODO` entry.

## Entry format

Every task is one top-level heading:

```org
* TODO <area>: <short imperative title>  :tag1:tag2:
  :PROPERTIES:
  :CREATED:  [YYYY-MM-DD Day HH:MM]
  :ID:       <kebab-case-id>
  :END:

** Request
   What and why, with the relevant symbols and code locations.

** Done when
   - [ ] Observable check.
```

Required parts: the heading, the `:PROPERTIES:` drawer with `:CREATED:` and a unique `:ID:`, `** Request`, and `** Done when`. Add `:BRANCH: <name>` to the drawer only when the task applies to one branch. When status is `DONE`, also add `:CLOSED: [YYYY-MM-DD Day HH:MM]` and change `TODO` to `DONE`.

Keep the section order `** Request`, optional `** Plan`, optional `** Risks`, `** Done when`. Include `** Plan` or `** Risks` only when they add information beyond the diff: `** Plan` is numbered, concrete, and ordered, with the last step a verification; `** Risks` lists breaking changes, behavioral drift, and collisions. Omit both for small single-concern entries.

A completed fast-path entry looks like:

```org
* DONE cli: Add --quiet flag  :cli:
  :PROPERTIES:
  :CREATED:  [2026-12-24 Thu 11:30]
  :CLOSED:   [2026-12-24 Thu 11:32]
  :ID:       cli-quiet-flag
  :END:

** Request
   User asked to add a `--quiet` flag that suppresses progress output; parsing is in ~cmd/tool/main.go:20-45~.

** Done when
   - [X] `--quiet` suppresses progress output without changing exit codes; `go test ./...` passes.
   Result: added `--quiet` in ~cmd/tool/main.go~ and a test; verified with `go test ./...` and a `--quiet` smoke run.
```

### Conventions

- `<area>` names the package or subject, e.g. `ast:`, `cli:`, `docs:`. Tags are short and lowercase: `:cli:`, `:docs:`, `:bug:`, `:refactor:`.
- `:CREATED:`, `:CLOSED:`, and `:BRANCH:` use the values shown above. `:ID:` is unique, descriptive kebab-case (e.g. `cli-quiet-flag`).
- Tasks are repository-wide by default. A task without `:BRANCH:` applies to every branch.
- Reference code with org markup and exact line numbers, and name the symbol next to them: `~cmd/dice/commands.go:35-45~ (evalCommand)`, not bare filenames. Line numbers let the implementing agent re-verify the reference after code moves.
- `** Request` states the bare user intent and cites the symbols and paths needed to implement without re-discovery. Do not restate conversation history or duplicate the diff in prose; for a single-concern entry one line is enough.
- `** Done when` items must be observable: `make test` green, `go vet ./...` clean, a specific parse or CLI result, etc. Use one check for a single-concern task and multiple checks only for multi-concern tasks.
- Flip a checkbox to `- [X]` only after evidence from a test, build, or smoke run. A completed entry gets one plain `Result: <what changed>; verified with <checks>` line after the checked boxes, with no heading and no bullet. Do not add result lines to old existing entries.

## Workflows

### Fast-path completion

Use this for tracked non-trivial work completed and verified in the same turn:

1. Finish the work and pass the checks first; do not write an open entry.
2. Append one `DONE` entry with `:CLOSED:`, checked `- [X]` boxes, and a `Result:` line.
3. If the turn ends before verification or the work grows beyond one turn, append or keep an open `TODO` entry with the current state before ending the turn.
4. If the user explicitly asks to record an already-finished tweak, append `DONE` when verified; otherwise append an open `TODO` entry.
5. Skipped small tweaks leave no entry.

### Add an open task

1. Resolve `$TODO` as described above. Use cheap lookups instead of reading the whole file:
   - `tail -n 80 "$TODO"` for current style.
   - `grep -n ':ID:' "$TODO"` for ID collisions.
   - `grep -n '^\* TODO' "$TODO"` for open duplicates.
   - If the request may duplicate closed work, `grep -n '<keyword>' "$TODO"` and read only the matching entries.
2. Write the request from the user's own words and verified code inspection on the current branch. Never invent scope the user did not ask for.
3. Run `git branch --show-current`; add `:BRANCH: <name>` only if the task applies to one branch.
4. Append the entry at the end of the file, matching the section order: `Request`, optional `Plan` and `Risks`, `Done when`.
5. Confirm the appended entry with one `tail` of its lines: heading, drawer, and checkboxes well formed. Do not re-read the full file or repeat a format audit.

### Update a task

- Check the current branch with `git branch --show-current`. Before changing an entry, check that its `:BRANCH:` matches or is absent.
- Re-anchor line references against the current branch before updating them. If a recorded path or line belongs to another branch and does not match the current tree, correct it now and record the new location; leave branch-specific code unchanged.
- Flip checkboxes (`- [ ]` to `- [X]`) only when the condition is verified.
- Record new findings inside the existing section rather than creating a parallel entry for the same task.
- If file:line references went stale because code moved, update them.
- When every Done-when box is checked, change `TODO` to `DONE`, add a `:CLOSED: [YYYY-MM-DD Day HH:MM]` property, and add one `Result:` line after the checked boxes. Deleting entries requires explicit user approval.

### Find open tasks

Resolve `$TODO` first, then run:

```sh
grep -n '^\* TODO' "$TODO"   # open tasks
grep -n '\[ \]' "$TODO"      # unchecked items
```

Check `git branch --show-current` and ignore entries whose `:BRANCH:` names a different branch. Entries without `:BRANCH:` apply to every branch.

### Start implementing a task

Enter this workflow only when the user explicitly asks to implement or start this specific task, or when an inbound change request is itself the instruction to make the change. Treat `** Request` as the spec and `** Plan`, when present, as the steps. Check the current branch with `git branch --show-current`; do not start a task whose `:BRANCH:` names another branch unless the user says otherwise. Before editing code, re-verify every `file:line` reference against the current branch; if the tree has changed, update the entry first, then implement. Finish by running the entry's Done-when checks.

## Golden rules

- Adding, finding, or updating a task is a terminal operation: do that requested thing, report it, and stop. Discussing, mapping, or planning a task is never an instruction to implement it.
- Enter "Start implementing a task" only when the user explicitly asks to implement or start that specific task, or when an inbound change request is itself the instruction to make the change. If the user says only add to TODO.org, append the entry and nothing else — no spike, no code, no dependency changes.
- Record only tasks the user asked for, including non-trivial inbound change requests; small tweaks skip TODO.org unless the user asks. Do not add your own backlog items.
- Never mark work done without evidence from tests, builds, or smoke runs.
- Keep entries dense and factual; no filler, restated conversation, or prose duplicating the diff.
