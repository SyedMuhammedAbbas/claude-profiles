# Claude profiles for macOS

Run two Claude desktop accounts side by side, Personal and Work, each with its own sign-in, chats and Claude Code settings.

## Set up a new Mac

1. Install the Claude desktop app from https://claude.ai/download into Applications.
2. Get this repo (it is private, so sign in to GitHub on the new Mac first) and run the setup:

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

## My toolkit

The other repos that go with this one, in the order to set them up on a new Mac.

| Order | Repo | What it is for |
|---|---|---|
| 1 | **claude-profiles** (this one) | Personal and Work Claude side by side |
| 2 | [abbas-skills](https://github.com/SyedMuhammedAbbas/abbas-skills) | My skills, subagents and working rules |
| 3 | [scale-ready](https://github.com/SyedMuhammedAbbas/scale-ready) | A skill that plans an app so it holds up when users arrive |
| 4 | [motion-studio](https://github.com/SyedMuhammedAbbas/motion-studio) | Makes motion graphics videos from code |
| 5 | [youtube-studio](https://github.com/SyedMuhammedAbbas/youtube-studio) | Scripts, scenes and thumbnails for the Flowhand channel. Needs motion-studio |
| Optional | [claude-agent-factory](https://github.com/SyedMuhammedAbbas/claude-agent-factory) | Agents, an approval gate and a dashboard. Built for Windows |
| Work | [emergen-agent-stack](https://github.com/SyedMuhammedAbbas/emergen-agent-stack) | The same idea for the company team. Windows |
