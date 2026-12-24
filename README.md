# Claude profiles for macOS

**Two Claude accounts open at the same time on one Mac, with no signing in and out.**

The setup makes two apps, Claude Personal and Claude Work. Each keeps its own sign-in, chats and Claude Code settings.

## Set up a new Mac

1. Install the Claude desktop app from https://claude.ai/download into Applications.
2. Get this repo and run the setup:

```bash
git clone https://github.com/SyedMuhammedAbbas/claude-profiles.git ~/claude-profiles
```

```bash
bash ~/claude-profiles/setup.sh
```

3. Open **Claude Personal** from the Applications folder in your home folder and sign in.

## Sign in to Work

1. Open **Claude Work**.
2. Run this, then sign in from the Claude Work window straight away:

```bash
~/ClaudeProfiles/bin/arm.sh Work
```

The browser sends the finished sign-in to Work once. After that, sign-ins go to Personal again.

From then on, open Claude only with the two apps, and drag both to the Dock.

## Where things live

| | Personal | Work |
|---|---|---|
| App data and sign-in | `~/Library/Application Support/Claude` | `~/Library/Application Support/Claude-Work` |
| Claude Code settings | `~/.claude-personal` | `~/.claude-work` |

Skills and agents are shared from `~/.claude/skills` and `~/.claude/agents`.

To use a profile in a terminal: `CLAUDE_CONFIG_DIR=~/.claude-work claude`

Running the setup again moves the old apps and scripts to `~/ClaudeProfiles/backup-<date>`. Nothing is deleted.

## If a sign-in lands in the wrong profile

The Claude app can take sign-in links back when it opens. Run `arm.sh Work` after Claude Work is already open, then sign in.

## Not included

Accounts, tokens, chats, memory, settings, rules and skills are not in this repo. Sign in again on each Mac.

## Test

```bash
bash test/run.sh
```

## Goes well with

| Repo | What it is for |
|---|---|
| [abbas-skills](https://github.com/SyedMuhammedAbbas/abbas-skills) | Claude Code skills, subagents and working rules |
| [claude-agent-factory](https://github.com/SyedMuhammedAbbas/claude-agent-factory) | Agents, an approval gate and a local dashboard. Built for Windows |

## Good to know

This is an unofficial project, not made or supported by Anthropic. It starts the normal Claude app with a separate data folder, so an app update could change how it behaves.

MIT licence, see [LICENSE](LICENSE).
