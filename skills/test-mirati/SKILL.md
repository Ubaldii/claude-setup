---
name: test-mirati
description: Builds quietly once (when the stack has a build step) and runs only the tests covering the code touched in the current change (changed files, new tests, architecture/convention tests when a convention may be affected) without rebuilding - never the full suite. Stack-agnostic - the commands come from the project's CLAUDE.md. Use it whenever a build or tests have to be run after a change, by the main agent or by a-dev.
argument-hint: "[extra test classes or files to include]"
---

# Focused tests

The full suite belongs to the user: you run **only** what covers the change. If you cannot tell which
tests cover a file, say so in the report - do not widen the run to a whole project or package "for
safety".

## Context

- Branch: !`git branch --show-current`
- Uncommitted changes: !`git status --short`
- Files changed on the branch: !`git diff --name-only main...HEAD`

Extra from the caller: $ARGUMENTS

If the lists above are empty or missing (the skill was preloaded before the change), run the same
three commands yourself before choosing.

## 0. Find the commands

- The build/check command and the focused-test command come from the project's `CLAUDE.md`.
- If it has none, look in the project's own files (README, CI workflow, task runner or manifest
  scripts) for the commands the project already uses. Do not invent a toolchain.
- If they are still unclear, ask the user, and suggest adding them to the project's `CLAUDE.md` so
  the next run does not have to look.

## 1. Build, quietly

- If the stack has a compile/build step, run it with the quietest verbosity the tool offers: errors
  only. If it has none, run the static check the project lists (type check, lint), if any.
- No Docker on this machine: never pick or run tests that need a container; list them as skipped.
- Fix and rebuild until it is green; do not paste the full log into your context or report, only the
  errors that mattered.
- If you are working **in parallel** with another agent (the prompt says so), do not build: the main
  agent builds once all are done.

## 2. Choose the tests

If the project has **no tests yet**, say so in one line and stop here: the build/check is the check.

For every changed file, in this order:

1. **A changed or new test file** -> its tests, always.
2. **A production unit** (class, module, function) -> the tests named after it, then the tests that
   reference it (grep its name in the test folders). Prefer the narrowest selector: a test class or
   file over a project or package.
3. **A view / template** -> the rendering tests that render it (grep its path or name).
4. **A client-side script** -> its own test file, run alone.
5. **A convention-shaped change** - project/package manifests, a new dependency or project
   reference, a new endpoint, a new view, a new registration, a new service -> also the project's
   architecture / convention tests, if it has them.

Do not add tests "just in case" beyond these rules. The caller may add tests through `$ARGUMENTS`.

## 3. Run them

- Use the focused-test command from step 0, **without rebuilding** when the build above already ran
  (use the runner's no-build option if it rebuilds by default).
- All the selected tests go in **one** run, with the runner's filter syntax, not one run per test.
- Do not rerun a red test hoping it turns green: read the failure.

## 4. Report

- the build/check outcome (green, or the errors left);
- the tests run and **why** each one (which changed file it covers);
- the real outcome: passed / failed / skipped counts, failure messages **verbatim**;
- changed files for which no test was found;
- a closing line: **"Suite completa da lanciare a cura dell'utente."**
