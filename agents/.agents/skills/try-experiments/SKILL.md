---
name: try-experiments
description: Use try to manage scratch experiments and prototypes. Use when starting or opening an experiment, cloning a repository for a scratch trial, creating a worktree experiment, or when the user mentions try, TRY_PATH, or ~/scratch.
---

# Experiments with try

`try` keeps scratch experiments in one directory instead of scattering them across `/tmp` and project folders. The directory is configured by `TRY_PATH`; check the environment first. In this setup it is `~/scratch`.

## Working with experiments

- List the `TRY_PATH` directory and reuse a matching existing experiment before creating a new one.
- Let `try` create directories and choose their names. Do not construct or parse its date prefixes or suffixes; treat experiment directory names as opaque labels.
- Run `try --help` to see the current commands and syntax before relying on a subcommand.
- Common documented flows include creating a dated experiment directory or Git worktree from a directory or repository, cloning a repository or GitHub pull request URL as an experiment, and the interactive selector (`try <query>`) for browsing and creating entries.
- The interactive selector and the shell wrapper need a terminal. Do not launch the bare `try` selector from an agent tool call. Prefer documented non-interactive commands, and check their output before applying any shell commands.

## Safety

- Do not delete, rename, or promote/graduate experiments unless the user asks.
- Do not move experiments into normal project directories on your own; try treats those as separate from experiments.
- Report the absolute path you used and tell the user how to open it with their shell integration (for example `try <query>`).
