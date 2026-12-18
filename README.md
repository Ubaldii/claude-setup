# claude-setup

The agents, skills and rules I use every day with [Claude Code](https://claude.com/claude-code).

I use Claude Code as a pair programmer on web apps (C# / .NET, JavaScript).
This repo is my personal setup, shared so that anyone can read it, copy it and adapt it.

## What's inside

| Folder | Contents | Goes in |
|---|---|---|
| [`agents/`](agents/) | Subagents with a narrow job (implementation, review, issues, docs research) | `~/.claude/agents/` |
| [`skills/`](skills/) | Reusable procedures that Claude loads when a task needs them | `~/.claude/skills/` |
| [`rules/`](rules/) | Global rules: `CLAUDE.md`, Git conventions, comments | `~/.claude/` (`CLAUDE.md`) and `~/.claude/rules/` (the rest) |

The agents and skills are written in English, and they answer in Italian.

### Agents

| Agent | Model | What it does |
|---|---|---|
| [`a-dev`](agents/a-dev.md) | Opus | Implements one complete vertical slice (data, services, endpoints, UI, tests) of a large change, working from a handoff file. Several can run in parallel. |
| [`a-review`](agents/a-review.md) | Opus | Independent, read-only reviewer: checks a-dev's diff, or a branch or PR when asked. Every finding is verified in the code, never assumed. |
| [`a-reader`](agents/a-reader.md) | Sonnet | Maps the code involved in an issue once, and writes a self-contained handoff file. |
| [`a-story`](agents/a-story.md) | Sonnet | Writes GitHub issues (User Story, Bug, Chore) from the team templates, and asks instead of guessing. |
| [`a-doc`](agents/a-doc.md) | Sonnet | Researches official documentation (Microsoft Learn, library docs, GitHub) and returns sourced answers. |

### Skills

| Skill | What it does |
|---|---|
| [`flusso-agenti`](skills/flusso-agenti/SKILL.md) | Decides how many agents a change needs by its size (none, one a-dev per slice, several in parallel, then one a-review) and how context passes between them through a single handoff file. |
| [`regole-codice`](skills/regole-codice/SKILL.md) | Default coding rules for server code, UI and tests on any stack, plus the review checklist. Project rules always win. |
| [`test-mirati`](skills/test-mirati/SKILL.md) | Builds once and runs only the tests that cover the change, never the full suite. |
| [`crea-issue`](skills/crea-issue/SKILL.md) | From a description to a published GitHub issue: a-reader maps the code, a-story writes it, I approve it, a PowerShell script publishes it through the REST API. |
| [`create-pr`](skills/create-pr/SKILL.md) | `/create-pr`: commits with the title only, pushes and opens a **draft** PR in the project's format, then stops. Only I start it. |

### Rules

Rules are loaded in **every** session; skills only when a task needs them. So conventions that apply
all the time live here.

| File | What it says |
|---|---|
| [`rules/CLAUDE.md`](rules/CLAUDE.md) | My global instructions: how a new project starts (`README.md`, `CLAUDE.md`, `.gitignore`), prefer no-build solutions, the traps of Windows PowerShell 5.1. Goes in `~/.claude/CLAUDE.md`. |
| [`rules/git.md`](rules/git.md) | Branch names, commit titles (Conventional Commits + ticket), draft PRs with checkbox descriptions, no force-push, nothing pushed unless I ask. |
| [`rules/comments.md`](rules/comments.md) | Comments explain the *why*, never the history of the code; no commented-out code; TODOs carry a ticket. |

## The flow

```
small / medium change  ->  main session (regole-codice + test-mirati)
large change           ->  handoff file  ->  a-dev (one per slice)  ->  a-review  ->  fixes back to a-dev
new issue              ->  a-reader  ->  a-story  ->  my approval  ->  published
```

## How I work with them

- **Agents only when they pay off.** Small and medium changes stay in the main session; agents start cold, so they get one handoff file with everything they need instead of re-exploring the repo.
- **Reviewers propose, they never edit.** Decisions about behavior, product rules or design always come back to me.
- **Context lives in the repo.** Every project has its own `CLAUDE.md` (stack, file map, conventions, known traps), and architecture rules in `.claude/rules/`.
- **Rules win over requests.** When a request goes against a rule, Claude explains the rule and proposes the right way. Rules change only through a commit.
- **Decisions are written down**, in `docs/` or in an Obsidian vault, never left in a chat.

## Using them

Copy the files you want into your own `~/.claude/` folder (on Windows `C:\Users\<you>\.claude\`), keeping the same subfolders.
Read them first and adapt them: some paths and names refer to my machine and my projects.

## Contributing

This is a personal setup, so changes go through me: only I can push, and every pull request needs my review.
Ideas and suggestions are welcome as [issues](../../issues).

## License

[MIT](LICENSE)
