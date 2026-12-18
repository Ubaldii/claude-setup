---
name: crea-issue
description: Full flow for a GitHub issue - User Story, Bug or Chore - from the user's description to the published issue - a-reader maps the code, a-story writes the text from the a-reader handoff file, the user answers the open questions and approves, then the issue is published through the REST API (no gh, no SSH). Use it when the user asks to write a story, bug or chore.
argument-hint: "[owner/progetto]-[repo locale] <descrizione di cosa deve fare la storia>"
---

# Create a GitHub issue

Request: $ARGUMENTS

## 0. Read the request

- Before the description there can be, separated by spaces, a **target repository** (`owner/name` or
  a `github.com` URL) and a **local repository path** (an existing folder). Both are optional: without
  the first the target is the `origin` of the local repository, without the second the code is read
  from the current folder. Everything else is the **description**.
- If the local repository is not the checkout of the target repository (compare its `origin`), say so
  and ask before going on: a-reader would map the wrong code.
- a-reader and a-story work **in the local repository**: give them its path in the prompt.
- If the description is missing or too thin to start (no actor, no behavior), ask for it now.

## 1. Map the code - `a-reader`

Pass it the description verbatim and the handoff file path (`<scratchpad>/handoff-<slug>.md`), and
ask for: files and layers involved, current behavior, the project rules that apply, and anything
that suggests whether it is a User Story, a Bug or a Chore.

## 2. Write - `a-story`

Pass it the user's description verbatim and the handoff file path (not its content). It picks the template, writes title
and body in Italian, and returns **open questions** instead of guessing.

## 3. Questions - to the user

Ask the user a-story's open questions (group them; use the question tool when the answers are
choices). Do not answer them on the user's behalf, not even with "reasonable" defaults. Fill the
answers into the draft **yourself** (replace the `<!-- TODO -->` markers): no second a-story round.
If an answer opens a new question, ask the user that too, until no marker is left.

## 4. Approval

Show the user the complete title and body, as they will be published, plus the issue type. Publish
**only** after an explicit ok on this exact text; if anything changes afterwards, show it again.

## 5. Publish

1. Body to a file in the scratchpad (never in the repository), UTF-8, exactly the approved text.
2. Type from the template's `type:` frontmatter in `.github/ISSUE_TEMPLATE/` of the target
   repository. If the template has none, publish without a type and say so. Labels/assignees only
   if asked.
3. Dry run, then the same command without `-DryRun`:

   ```powershell
   & "$HOME/.claude/skills/crea-issue/crea-issue.ps1" -Title "<titolo>" -BodyFile "<scratchpad>/issue.md" -Type bug -DryRun
   ```

   Add `-Repo owner/name` whenever a target repository or a local path was given: without it the
   script uses the `origin` of the current folder. Add `-Milestone "<titolo>"` when the user asked
   for one: it must already exist on the repository, otherwise the script stops before creating.

Rules: never print or pass the token around (the script reads it); one run is one issue - on failure
read the error before retrying, and if it failed after the POST check the latest issues first, so as
not to create duplicates; a type warning means the issue was created without a type.

## Report

Issue number and link, type applied (or why missing). The issue is **not** on the project board: say
so.
