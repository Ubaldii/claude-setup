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

### Agents

| Agent | What it does |
|---|---|
| _coming soon_ | |

## How I work with them

- **The main session writes the code.** Agents research, review and propose; the main session applies changes and explains them.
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
