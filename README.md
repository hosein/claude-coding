# claude-coding

A personal, portable Claude Code toolkit — reusable software-craft skills
and working preferences that apply across (almost) every project, kept in
one place that grows organically over time.

This repo is the **single source of truth**. Edit here; every project picks
up the change.

## Hard rule: no project- or company-specific content

Everything in this repo is **generic craft** — "how to develop software,"
not "how any particular project is built." No client/employer names, no
proprietary architecture or business logic, no internal hostnames, IPs, or
secrets. Project-specific context (a project's own skills, conventions, and
memory) stays with that project, never here.

## What's in it

```
claude-coding/
├── .claude-plugin/
│   └── plugin.json          # plugin manifest (name: claude-coding)
├── skills/
│   ├── record-decision/     # generic decision-recording skill
│   │   └── SKILL.md
│   ├── render-pdf/          # HTML to PDF with headless Chrome, then check and look
│   │   ├── SKILL.md
│   │   └── render.sh
│   └── close-out/           # end-of-session state, commits, verified sync report
│       ├── SKILL.md
│       └── repo-state.sh
├── guidance/
│   └── craft.md             # portable working preferences (always-on)
└── README.md
```

Two delivery mechanisms, each doing what it's best at:

- **Skills** (`skills/`) — invokable procedures, delivered as a **plugin**,
  namespaced as `/claude-coding:<name>`. Loaded on demand.
- **Guidance** (`guidance/craft.md`) — always-on working preferences,
  pulled into the global `~/.claude/CLAUDE.md` via an `@import` so it loads
  in every project, every session.

## Setup (once per machine)

Install the skills as a plugin from this local path:

```
/plugin marketplace add ~/workspace/repos/claude-coding
/plugin install claude-coding@claude-coding
```

Wire the always-on guidance into the global personal CLAUDE.md
(`~/.claude/CLAUDE.md`), which loads in every project but lives only on this
machine — never in any project repo:

```markdown
@/home/hosein/workspace/repos/claude-coding/guidance/craft.md
```

## Updating

Edit files here and commit. Then:

- **Guidance** re-reads automatically on the next session (it's imported by
  path).
- **Skills** — `git pull` this repo; because `plugin.json` omits a
  `version`, each commit is treated as a new version, so refreshing the
  marketplace / reloading plugins picks up the change.

## Growing it

Add a skill when a genuinely portable, repeated friction shows up — and only
the genuinely-additive part. Resist adding methodology that just restates
what a project's own context already carries. When in doubt, prefer a few
lines in `guidance/craft.md` over a whole new skill.

## License

MIT. See [LICENSE](LICENSE).
