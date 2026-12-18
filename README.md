# claude-setup

The agents, skills and rules I use every day with [Claude Code](https://claude.com/claude-code).

I use Claude Code as a pair programmer on web apps (C# / .NET, vanilla JS) and on games in Unity.
This repo is my personal setup, shared so that anyone can read it, copy it and adapt it.

## What's inside

| Folder | Contents | Goes in |
|---|---|---|
| [`agents/`](agents/) | Subagents with a narrow job (research, review, ...) | `~/.claude/agents/` |
| [`skills/`](skills/) | Reusable procedures that Claude loads when a task needs them | `~/.claude/skills/` |
| [`rules/`](rules/) | Global rules and conventions (my `CLAUDE.md`) | `~/.claude/` |

The agents and skills are written in English, and they answer in Italian.

### Agents

**Web development** (the `a-` agents)

| Agent | Model | What it does |
|---|---|---|
| [`a-dev`](agents/a-dev.md) | Opus | Implements one complete vertical slice (data, services, endpoints, UI, tests) of a large change, working from a handoff file. Several can run in parallel. |
| [`a-review`](agents/a-review.md) | Opus | Independent, read-only reviewer: checks a-dev's diff, or a branch or PR when asked. Every finding is verified in the code, never assumed. |
| [`a-reader`](agents/a-reader.md) | Sonnet | Maps the code involved in an issue once, and writes a self-contained handoff file. |
| [`a-story`](agents/a-story.md) | Sonnet | Writes GitHub issues (User Story, Bug, Chore) from the team templates, and asks instead of guessing. |
| [`a-doc`](agents/a-doc.md) | Sonnet | Researches official documentation (Microsoft Learn, library docs, GitHub) and returns sourced answers. |

**Unity** (the `u-` agents)

| Agent | Model | What it does |
|---|---|---|
| [`u-review`](agents/u-review.md) | Sonnet | Reviews C# changes **and** the editor side (scenes, prefabs, Inspector values, Project Settings, Console log) to find why something does not work in game. |
| [`u-ricerca`](agents/u-ricerca.md) | Sonnet | Finds Unity docs, tutorials and free assets for the Unity version in use, with the offer date verified. |

### Skills

| Skill | What it does |
|---|---|
| [`flusso-agenti`](skills/flusso-agenti/SKILL.md) | Decides how many agents a change needs by its size (none, one a-dev per slice, several in parallel, then one a-review) and how context passes between them through a single handoff file. |
| [`regole-codice`](skills/regole-codice/SKILL.md) | Default coding rules for server code, UI and tests on any stack, plus the review checklist. Project rules always win. |
| [`test-mirati`](skills/test-mirati/SKILL.md) | Builds once and runs only the tests that cover the change, never the full suite. |
| [`crea-issue`](skills/crea-issue/SKILL.md) | From a description to a published GitHub issue: a-reader maps the code, a-story writes it, I approve it, a PowerShell script publishes it through the REST API. |
| [`create-pr`](skills/create-pr/SKILL.md) | `/create-pr`: commits with the title only, pushes and opens a **draft** PR in the project's format, then stops. Only I start it. |

### Rules

[`rules/CLAUDE.md`](rules/CLAUDE.md) holds my global rules: how a new project starts (`README.md`, `CLAUDE.md`, `.gitignore`), no commits or PRs unless I ask, prefer no-build solutions, and the traps of Windows PowerShell 5.1.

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
