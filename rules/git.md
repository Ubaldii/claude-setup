# Git: branches, commits, pull requests

Always loaded. A project's own `CLAUDE.md`, `.claude/rules/`, `CONTRIBUTING.md` or PR template win
over these defaults.

- **No commit, push or PR unless I ask.** At the end of the work remind me of `/create-pr` in one line;
  do not propose a commit message.
- **Never on the default branch**: one short branch per ticket, `<PREFIX>-<n>/<short-name>` in
  kebab-case (e.g. `PROJ-123/order-export`). Never rename a branch on your own.
- **Commit title only**, no body and no trailers:
  `<type>(#<ticket>): <description>`, with `<type>` one of `feat`, `fix`, `refactor`, `test`,
  `chore`, `docs` (Conventional Commits). The ticket number comes from the branch name: if it is
  missing, ask.
- **The description goes in the PR**, as `- [ ]` lines, one per behavior changed. PRs open as
  **draft**.
- Stage files by name, never `git add -A` blindly; never commit secrets, `.env` files, build output or
  local settings.
- **Never force-push, rebase or amend** pushed commits. If a push is rejected, report it and stop.
- Do not touch uncommitted changes you did not make: they are mine.
