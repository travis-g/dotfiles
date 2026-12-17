---
name: composite-commits
description: Split uncommitted changes into one or more logical commits ("composite commits"), honoring repository-specific commit guidance when present. Use when the user asks to make composite commit(s), commit the working tree, or split changes into commits.
---

# Making composite commits

Turn the uncommitted working tree into one or more clean, self-contained commits. Repository-specific commit guidance, when present, wins over the defaults here.

## 1. Load repository guidance first

Look for commit rules in the repo before touching git:

- `AGENTS.md`, `CONTRIBUTING*`, and commit sections in `README*`.
- `.gitmessage`, commitlint / commitizen / semantic-release config.
- `.pre-commit-config.yaml`, `.githooks/`, `.git/hooks/` and installed hooks.
- `Makefile`, `package.json` scripts, and other check/build entry points.

Apply any rules the repo states about message format, commit gates, staging, ignored or untracked files, version bumps, and push or publish restrictions. If the repo has no guidance, use the defaults below.

## 2. Safety rules

- Never stage secrets or ignored files. Do not force-add ignored files.
- Never put real hostnames, IP addresses, local paths, or secret URLs in commit messages or committed files. Use neutral placeholders such as `jellyfin.example:8096` or `/path/to/checkout`.
- Do not push or publish unless the user asks and the repo allows it.
- Do not install packages or tools without explicit user approval.
- Keep commit messages and docs free of easily drifting details: no tool or test counts, exact server versions, or `file:line` references.
- Leave pre-existing unrelated edits uncommitted. Stage explicit paths, or selected hunks and lines within them, never `git add -A` or `git add .` blindly.

## 3. Triage the working tree

1. Run `git status --short`, `git diff --stat`, the full `git diff`, and list untracked files.
2. Check recent `git log` for message style and prefixes.
3. Separate the changes worth committing from files the repo guidance or `.gitignore` already excludes.
4. Decide whether the change set can be split into independent logical commits.

If the change set can be split into meaningful commits, propose the split first and wait for approval. The proposal lists each commit in order: its concern, the whole files or specific hunks and lines it includes, its message, and the check it must pass. Skip the proposal only when the user explicitly asks for a single commit or the change set cannot be split.

If the change set cannot be split, make one commit directly in the repo's message style.

## 4. Build the commits

Order commits so each one stands alone and builds on the previous one:

1. Stage only what belongs to the current concern: whole files, or specific hunks and lines when one file mixes concerns (`git add -p`, `git apply --cached`).
2. Run the repository check or gate for that commit. Use the repo's command when guidance names one; otherwise use the relevant test, typecheck, lint, or build command. Run a live smoke check when the change affects a live integration.
3. Commit with a message that matches the repo's format and recent history.
4. Repeat for the next concern.

After splitting a working tree, verify the final committed tree matches the original tracked content. Report each commit made (short hash and subject) and list any files left uncommitted.

## 5. Message defaults

Follow repo guidance when it exists. Otherwise match the style of recent commits in the repository.

If the repository has no style to follow, use a Conventional Commits prefix (`feat:`, `fix:`, `chore:`, `docs:`, `test:`, `build:`) and an imperative subject. Use body bullets to state what changed and why when the subject alone is not enough.

## Golden rules

- Repo-specific commit guidance overrides every default in this skill.
- Propose a split whenever the changes could be split into more than one logical commit.
- Staging granularity is file, hunk, or line. A file that mixes concerns is a reason to split finer, not to widen a commit.
- Every commit must satisfy the repo's gate on its own.
- Never commit secrets, ignored files, or unrelated edits.
