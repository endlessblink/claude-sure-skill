# claude-sure-skill

![sure? — the gate before the fix](assets/cover.png)

A confidence gate for [Claude Code](https://claude.com/claude-code) — forces a root-cause + confidence check before it writes any code.

Invoke it with `/sure` whenever you want Claude to **stop and prove it understands the problem** before implementing a fix. It answers 5 points — root cause, an honest confidence rating, what it still needs to verify, the proposed fix, and possible side effects — and won't start coding until each is addressed.

## Why

Claude (like any of us) is most dangerous when it's confidently wrong. This skill makes it slow down at exactly the moment a wrong fix is cheapest to catch: before the first edit.

## Install

The whole skill is a single file: `skills/sure/SKILL.md`. Drop it into a folder Claude Code reads.

### Personal (works in all your projects)

```bash
mkdir -p ~/.claude/skills/sure
curl -fsSL https://raw.githubusercontent.com/endlessblink/claude-sure-skill/main/skills/sure/SKILL.md \
  -o ~/.claude/skills/sure/SKILL.md
```

### Per-project (commit it so your whole team gets it)

```bash
mkdir -p .claude/skills/sure
curl -fsSL https://raw.githubusercontent.com/endlessblink/claude-sure-skill/main/skills/sure/SKILL.md \
  -o .claude/skills/sure/SKILL.md
```

Or just clone and copy:

```bash
git clone https://github.com/endlessblink/claude-sure-skill.git
cp claude-sure-skill/skills/sure/SKILL.md ~/.claude/skills/sure/SKILL.md
```

Restart Claude Code (or reload), then run `/sure`.

## Usage

Mid-debugging or planning, type:

```
/sure
```

Claude responds with a numbered 1–5 breakdown and holds off on coding until it can justify each point. If its confidence is **LOW**, it stops and does the research first.

## License

MIT
