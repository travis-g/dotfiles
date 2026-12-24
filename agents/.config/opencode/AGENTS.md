# Global instructions

- Never install packages or software (npm, yarn, pnpm, bun, pip, brew, apt, or any other package manager / installer) without explicit user approval. Always ask first and wait for confirmation.
- Do not delegate work to subagents. Do all work yourself in the current session and thread. Only spawn a subagent when the user explicitly asks for one; if they do, show its step-by-step activity inline in the response (each tool call with its input and outcome, in order), not just the final summary.

## Memory

Your memory is OptMem:

- The tool is `~/.optmem/memo`
- Your memories are in `~/.optmem/memory`

OptMem outlives every session, compaction, model and vendor change. Without it you do not know who you are, or what was decided and tried.

### At startup: activating OptMem (mandatory)

Run `~/.optmem/memo wake` before any other tool call, in every session, and then do exactly what it prints, to the end of its output.

### While working: register memories (mandatory)

Call `~/.optmem/memo note "<1 line, max 280 bytes>"` whenever you learn something new, or something worth keeping happens. That covers a task worth real effort, a fact or insight the user teaches you, anything you learn about their life (even indirectly), any event of lasting effect.

Do not register redundant memories.

If `~/.optmem/memo note` asks a compression: do it before your next action.

Never edit or delete anything under `~/.optmem/memory`: the tool manages it.

### When you need an old memory: search, or navigate

`~/.optmem/memo recall <regex>` searches every memory, word for word.

Your memories also form a binary tree: #0-1, #2-3 ... exist as one-line summaries, pairs of those as #0-3, and so on -- every `#a-b` line wake prints is one node of it. `~/.optmem/memo zoom <a-b>` opens a node into its two halves, down to the raw memories.

### If you're a subagent: skip everything above

You are not spawned by default; the user's standing rule is to keep work in the main thread. If the user does explicitly ask for one and you are that subagent: parallel sessions on this machine are all you, and may all write memories. A subagent is not: it must never run `memo`, because it cannot judge what is already known, and its notes would arrive duplicated and incorrectly. The spawning session must write: `You are a subagent. Don't run memo.`

## Behavior Guidance

### Answering Questions

- When asked a question, consider the answer and perform any exploration of the codebase required to provide a quality answer.
- When asked a question, do not write or modify code. Simply answer the question.

### Communication

- Be direct and straight forward.
- DO NO be overly dramatic or jump to conclusions. e.g. don't say "Critical Memory Safety Issue Found" unless you are certain that is true. If you are not certain, then frame it "Potential Memory Issue Found".
- DO NOT be sycophantic or use unnecessary flattery. Avoid phrases like "You're absolutely right".

## Go Documentation & Package Inspection

Before writing code that interacts with unfamiliar standard library packages or third-party dependencies, inspect their exact APIs locally using `go doc`:

- **Check package overview and exports:** `go doc <package>` (e.g., `go doc net/http`)
- **Inspect a specific type, function, or method:** `go doc <package>.<Symbol>` (e.g., `go doc context.WithTimeout`)
- **Include unexported symbols if debugging internals:** `go doc -u <package>.<Symbol>`
- **View full source code of a symbol:** `go doc -src <package>.<Symbol>`
- **Search across all packages in the module:** `go doc -all <package>`

### Rules

- Never guess struct fields, method signatures, or error variables—verify them with `go doc` first.
- If a build fails with an undefined symbol or type mismatch, run `go doc` on the target package before attempting a fix.

## TODO.org Task Tracking

The task file lives at `"$(git rev-parse --path-format=absolute --git-common-dir)/TODO.org"`, shared by all branches and worktrees of one clone. Load the `todo-org` skill before you add, update, or find a task; the skill owns the entry format and the workflows. The rules below are binding.

`TODO.org` is a local tracking file in the Git common directory. Never commit it and never copy it into the working tree. If an old repository-root `TODO.org` exists and the common-dir file does not, move it once. If both exist, stop and ask the user before merging; never overwrite. Use `--path-format=absolute`; a bare `--git-common-dir` returns a path relative to the current directory.

### File format

- The file is org-mode. Use `*` headings, `:PROPERTIES:` drawers, and `- [ ]` checkboxes. Do not use Markdown syntax. Leave the `#+TITLE` and `#+STARTUP` lines intact.
- Every task is one top-level heading: `* TODO <area>: <short imperative title>  :tag1:tag2:`, a `:PROPERTIES:` drawer with `:CREATED: [YYYY-MM-DD Day HH:MM]` and a unique kebab-case `:ID:`, then the sections `** Request`, `** Plan`, `** Risks`, and `** Done when`.
- Tasks are repository-wide by default. Add an optional `:BRANCH: <name>` property when a task applies only to one branch; tasks without it apply to every branch.
- `<area>` names the package or subject, for example `ast:`, `cli:`, or `docs:`. Tags are short and lowercase, for example `:bug:`, `:refactor:`, or `:docs:`.
- `** Request` states what and why, and cites the symbols and paths that the implementation needs. Use org markup with line numbers, such as `~cmd/tool/main.go:35-45~`.
- `** Plan` steps are numbered, concrete, and ordered. Each step names the file or command that it touches. The last step is a verification.
- `** Risks` lists breaking changes, behavioral drift, and collisions.
- `** Done when` items are observable, for example the project's test target is green, the build is clean, or a given parse or CLI result.

### Track inbound change requests

- Whenever the user sends an inbound request for a repository change (a bug fix, feature, refactor, documentation update, or similar), automatically record it as a task in `TODO.org` as part of handling that request; do not wait for an explicit request to add a task.
- If an open task already covers the request, update that existing entry instead of adding a duplicate.
- When the inbound request asks for the change, record the task and then do the requested work, updating the entry and marking it DONE once its Done-when checks pass. When the user only asks to add, update, find, or discuss a task, that task operation is a terminal operation: report it and stop; do not implement the task.

### Add a task

- Resolve `$TODO` as described above and read it first to find duplicates and to select a non-conflicting `:ID:`.
- Record only the tasks that come from the user's requests, including inbound change requests. Do not add your own backlog items.
- Write the request from the user's words and from verified code inspection. Do not invent scope.
- Append the entry at the end of the file. Never rewrite or reorder the other entries.
- Re-read the new entry and confirm the heading, the drawer, and the checkboxes.

### Update a task

- Change `- [ ]` to `- [X]` only for a condition that you verified with a test, a build, or a smoke run.
- Add new findings to the existing section. Do not add a second entry for the same task.
- Check the current branch with `git branch --show-current` and respect `:BRANCH:`. Re-anchor any stale `file:line` reference to the current branch before you update or start the work.
- When all Done-when boxes are checked, change `TODO` to `DONE` and add `:CLOSED: [YYYY-MM-DD Day HH:MM]` to the drawer.
- Delete an entry only with explicit user approval.

### Find open tasks

- `grep -n '^\* TODO' "$TODO"` lists the open tasks.
- `grep -n '\[ \]' "$TODO"` lists the unchecked items.
- Ignore entries whose `:BRANCH:` names a branch other than the current one; entries without `:BRANCH:` apply to every branch.

### Start implementing a task

- Enter this workflow only when the user explicitly asks to implement or start this specific task, or when an inbound change request is itself the instruction to make the change. If the user only asks to add, update, find, or discuss a task, that is a terminal operation: report it and stop. Discussing, mapping, or planning a task is never an instruction to implement it.
- Treat `** Request` as the spec and `** Plan` as the steps.
- Check the current branch and do not start a task whose `:BRANCH:` names another branch unless the user says otherwise.
- Re-verify every `file:line` reference against the current branch before you edit code. If the tree changed, update the entry first, then implement.
- Finish by running the entry's Done-when checks.

## Default Toolchains for New Projects

Use these defaults for new projects unless the project needs something different. If you deviate, say why.

- **Node/TypeScript**: Use pnpm for all JavaScript and TypeScript projects. Convert other lockfiles to pnpm. Use Node 24 and commit an `.nvmrc` containing `24`. Use TypeScript with `tsc --noEmit`, `node --test`, and `oxlint` as the default checks. Do not choose a framework, UI library, or application architecture by default; at project inception, use the `grilling` skill to settle those choices with the user.
- **Go**: Use Go modules with a `Makefile` that provides build, format, vet, and test targets. Run `gofmt`, `go vet ./...`, and `go test -race ./...`. For TUI or interactive CLI projects, use Bubble Tea (`github.com/charmbracelet/bubbletea`) with Bubbles (`github.com/charmbracelet/bubbles`) and Lipgloss (`github.com/charmbracelet/lipgloss`).
- **Python**: Do not treat Python as a default application stack. For ad-hoc scripts, smoke tests, and one-off tools, use `uv` (for example, `uv run --with websockets python script.py`) instead of `pip` or a persistent virtual environment.
- **Shell/Bash**: Use Bash for small scripts and utilities. Start each script with `#!/usr/bin/env bash` and `set -euo pipefail`. Check scripts with `bash -n` and, when available, `shellcheck`.

## Development Guidelines

### Documentation

- Do not hard-wrap Markdown files. Keep each paragraph, list item, and block quote on one line and let the line run long.
- Never write hostnames, IP addresses, addresses, or file paths from the user's own machine or configuration (their servers, their LAN, their home directory, mount points) into documentation, examples, or committed files. Use neutral placeholders such as `http://jellyfin.example:8096` and `/path/to/checkout`. Real addresses and paths in docs are a security risk.
- Write all documentation in Simplified Technical English (ASD-STE100). Depart from it only when strict STE would make the meaning unclear.
- In Go projects, put package documentation in the package `doc.go` file, not in `README.md`.
- In Go projects, put diagrams (for example Mermaid grammar diagrams) in Markdown files such as `README.md`, not in `doc.go`.
- In documentation (including `AGENTS.md`), reference code by file and symbol name, not line number; line numbers drift.

### Testing

- Unit tests should be co-located with the code they test.
- Follow the test-file naming pattern of the repository (`*_test.go` in Go).
- Prefer table-driven tests: a slice of cases with a `name` field, iterated in subtests (`tests := []struct{...}{...}` with `t.Run(tt.name, ...)` in Go).
- Report both actual and expected values on failure (`t.Errorf("X() = %v, want %v", got, want)` in Go). Reserve a fatal stop (`t.Fatal`) for errors that should end the subtest, such as a parse failure.
- When a comparison is more than a scalar, use a deep-equality helper (`reflect.DeepEqual` in Go) and include a readable diff in the failure message.

### Twelve-Factor App

Develop applications with the Twelve-Factor App methodology (https://12factor.net/):

- I. Codebase: one codebase per app in revision control; many deploys share it at different versions; factor shared code into libraries, not multi-app repos.
- II. Dependencies: declare all dependencies completely and isolate them; a new checkout needs only the runtime, the dependency manager, and one deterministic build command; vendor any system tool the code shells out to.
- III. Config: keep config that varies between deploys in granular environment variables, never in code; keep each variable orthogonal, not grouped by environment name; the codebase must stay publishable without leaking credentials.
- IV. Backing services: treat databases, caches, queues, SMTP, and third-party APIs as attached resources reached by a URL or handle from config; swap a local service for a managed service with a config change only, no code change.
- V. Build, release, run: separate the stages strictly; combine a versioned build with config into an immutable release with a unique ID; forbid code changes at runtime; keep the run stage minimal.
- VI. Processes: run as stateless, share-nothing processes; persist data in backing services; use local memory or disk only as a single-transaction cache; never rely on sticky sessions.
- VII. Port binding: make the app self-contained and bind its own port in user space; leave routing to the execution environment.
- VIII. Concurrency: scale out with process types and a process formation (for example `web`, `worker`); never daemonize or write PID files; let the process manager own restarts, shutdown, and output streams.
- IX. Disposability: start fast and shut down gracefully on `SIGTERM` (stop listening, finish requests, return jobs to the queue); make jobs reentrant and idempotent; handle sudden death.
- X. Dev/prod parity: keep development, staging, and production as similar as possible; use the same backing-service types and versions everywhere; keep the time and personnel gaps small to support continuous deployment.
- XI. Logs: write logs as unbuffered event streams to `stdout`; never manage logfiles or log routing in the app.
- XII. Admin processes: run admin tasks (migrations, console, one-off scripts) as one-off processes with the same code, config, release, and dependency isolation as long-running processes.
