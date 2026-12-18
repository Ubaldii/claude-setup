---
name: create-pr
description: Commits the current work with the title only, pushes the branch and opens a DRAFT pull request, with title and checkbox body in the project's format or, when the project has none, in the default one of this skill (Conventional Commits type plus the ticket number taken from the branch). Then it stops - no review, no CI watching. Only the user starts it by typing /create-pr.
disable-model-invocation: true
argument-hint: "[extra notes for the message]"
---

# Create PR

Typing `/create-pr` **is** the user's request to commit, push and open the PR: do not ask for a
further go-ahead, except in the stop cases below. Do only that: no review, no fixes, no CI watching,
no merge.

## Context

- Branch: !`git branch --show-current`
- Remote: !`git remote -v`
- Working tree: !`git status --short`
- Recent commits: !`git log --oneline -15`

Extra notes from the user: $ARGUMENTS

The **base** is the repository's default branch:
`gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`. Below it is `<base>`. Run
`git fetch origin <base>`, then read the commits (`git log --oneline origin/<base>..HEAD`) and the
whole change (`git diff origin/<base>`, plus the untracked files) before writing the message.

## 1. The project's format first

Look for the project's own rules on commit title, PR description and branch names: `CLAUDE.md`,
`.claude/rules/*.md`, `CONTRIBUTING.md`, the PR template (`.github/pull_request_template.md` or
`.github/PULL_REQUEST_TEMPLATE/`). **What they say wins** over section 3, point by point; section 3
covers what they leave out. Do not read them again if they are already in context.

Always, unless the user says otherwise: the commit carries **only the title**, the PR is a **draft**.

## 2. Stop cases - ask the user, do nothing else

- The branch is the default one.
- Nothing to commit **and** nothing to push.
- The branch name has no ticket number (`PROJ-123/allegati-contratto` -> `#123`): ask for it, do not
  invent it and do not drop it.
- The branch name breaks a naming rule the project states: say which one; never rename on your own.
- Among the changed or untracked files there is something that should not be committed: secrets
  (`.env`, local settings files, credentials), temporary or debug files, scratch output. List them.
- Some changes look unrelated to this work: list them and ask whether they go in.

## 3. The message (default format)

### Title - commit and PR

`<type>(#<n>): <short description>`

- `<type>`: `fix`, `feat`, `refactor`, `test`, `chore`, `docs` (Conventional Commits). Pick it from what
  the change does for the user, not from the files touched: a bug fix that also adds tests is `fix`.
- Description: short, lower case, the main changes separated by commas.
  E.g. `fix(#123): token, POST per delete allegato e fix migration allegati`.

### Body - in the PR, never in the commit

On a **new** PR it describes the whole branch, including what is being committed now. On a PR already
open it is only the section for this run's commit (section 5).

**As many sections as the work really has - often just one.** Split only when the branch holds
separate logical intents (a fix plus an unrelated hardening, a one-off utility to delete later); never
pad. One intent -> `- [ ]` lines directly. Several -> one bullet per intent (`**1st commit**`,
`**2nd commit**`, ...), grouped by intent, not by file.

`- [ ]` lines, short and very explanatory:

- **what** changes and **why** - the reason is the part that is not in the diff;
- when useful, the key signature or the number that proves it (tests tried in reverse, rows migrated);
  only numbers you really saw;
- in **bold** what the user must remember to do (a one-off utility to delete later, a script to run on
  an environment, a reminder to put in the calendar).

No code history ("prima c'era..."), no list of touched files, no generic lines like "aggiornati i test".

Language: Italian, unless the project says otherwise.

### Example

```markdown
fix(#123): annullamento ordine solo per admin

- [ ] L'annullamento è riservato agli admin: un operatore poteva annullare l'ordine di un altro utente.
- [ ] 2 test, provati a rovescio: senza il controllo sul ruolo cade quello dell'operatore.
```

## 4. Commit and push

- Stage the files of the work by name (never `git add -A` blindly), then `git commit -m "<title>"`:
  **title only**, no body and no trailers. Nothing to commit but commits to push: skip this step.
- Never `--no-verify` or skip signing; if a hook fails, report it and stop.
- `git push -u origin <branch>`. Never force-push: if the push is rejected, report it and stop.

## 5. Draft PR with `gh`

Write the body to a UTF-8 file in the scratchpad with the Write tool, never in the repository and never
inline in the command: quotes and accents break there.

1. **Existing PR?** `gh pr list --head <branch> --state open --json number,url,body,isDraft`. If there is
   one, do not create another: the push already added the commit. Update its **body** only (title and
   draft state stay as they are):
   - each `/create-pr` run is one section: `**1st commit**`, `**2nd commit**`, ... with its `- [ ]`
     lines indented below;
   - if the current body has no section heading yet, its lines become `**1st commit**`;
   - keep the existing sections as they are (they may have been edited on GitHub, boxes ticked) and
     append the new one, numbered after the last;
   - send it with `gh api -X PATCH "repos/{owner}/{repo}/pulls/<number>" -F "body=@<file>" --jq .html_url`
     (`gh` fills in `{owner}/{repo}` itself).
   - Nothing new was pushed: leave the body alone.
2. **Otherwise create it**:
   `gh pr create --draft --base <base> --head <branch> --title "<title>" --body-file "<file>"`.
3. If `gh` is missing or not logged in, say so and stop: the commit and the push stay valid. Never
   print a token.

## 6. Answer

The title, the body, the commit hash and the PR link (or the error). Nothing else.
