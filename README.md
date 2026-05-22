# Skills

A collection of skills that extend Claude's capabilities for specialized tasks.

## Available Skills

| Skill | Description |
|-------|-------------|
| [dns-troubleshooter](./skills/dns-troubleshooter/) | *It's not DNS / There's no way it's DNS / It was DNS.* Diagnose DNS issues including delegation verification, SPF validation, record conflicts, and authoritative vs local DNS comparison |
| [design-memo](./skills/design-memo/) | Produce polished, self-contained HTML design memos with Tufte-inspired layout and scrollytelling — the default output for any plan, design, or architecture proposal |

> **Copilot Compatible:** All skills in this repository work with both Claude and GitHub Copilot (December 2025+).

## Quick Install

### Claude Code Plugin (Recommended)

Install directly as a Claude Code plugin:

```bash
/plugin marketplace add statik/skills
/plugin install design-memo@statik-skills        # or
/plugin install dns-troubleshooter@statik-skills
```

### npx skills (vercel-labs/skills)

Install from this repo with the [agent skills CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add statik/skills                          # interactive: pick skills and agents
npx skills add statik/skills -s design-memo          # one skill
npx skills add statik/skills -s dns-troubleshooter -a claude-code -y
```

### Install Script

Use the install script for manual installation. Every platform flag accepts a skill name; omit it to install every skill in `skills/`:

```bash
# Clone the repo
git clone https://github.com/statik/skills.git
cd skills

# Install every skill to a specific platform
./install.sh --claude                            # Claude Code
./install.sh --codex                             # Codex CLI
./install.sh --opencode                          # OpenCode
./install.sh --desktop                           # Claude Desktop
./install.sh --copilot --all-skills /path/to/proj   # GitHub Copilot in a project
./install.sh --all                               # All global locations

# Or install just one skill
./install.sh --claude design-memo
./install.sh --copilot dns-troubleshooter /path/to/proj

# Or use just recipes (skill defaults to "all")
just install-claude                              # all skills
just install-claude design-memo                  # one skill
just install-all
```

## Installation

Skills can be added to Claude in several ways depending on your environment.

### Claude Code (CLI)

**Option 1: Plugin install (recommended)**

```bash
/plugin marketplace add statik/skills
/plugin install design-memo@statik-skills        # or
/plugin install dns-troubleshooter@statik-skills
```

**Option 2: Manual install**

Pick which skill(s) you want — examples below use `$SKILL` so the command applies to either.

```bash
# Clone the repo
git clone https://github.com/statik/skills.git
cd skills
SKILL=design-memo            # or dns-troubleshooter
```

Copy to a project:

```bash
cp -r skills/$SKILL /path/to/your/project/.claude/skills/
```

Or add globally to `~/.claude/skills/`:

```bash
mkdir -p ~/.claude/skills
cp -r skills/$SKILL ~/.claude/skills/
```

### Codex CLI

Codex loads skills from `$CODEX_HOME/skills` (defaults to `~/.codex/skills`):

```bash
# Codex requires OPENAI_API_KEY
export OPENAI_API_KEY="your-key"

SKILL=design-memo            # or dns-troubleshooter
mkdir -p ~/.codex/skills
cp -r skills/$SKILL ~/.codex/skills/
```

To run Codex with the skill available:

```bash
codex exec "Check if the SPF record for example.com is valid."
codex exec "Draft a design memo for the new auth service."
```

### OpenCode

OpenCode natively supports skills in the same format. Pick a skill and copy it to one of these locations:

```bash
SKILL=design-memo            # or dns-troubleshooter
```

**Project-level (recommended):**
```bash
# Native skills directory (OpenCode v1.0.190+)
cp -r skills/$SKILL /path/to/your/project/skill/

# Or the .opencode directory
cp -r skills/$SKILL /path/to/your/project/.opencode/skills/
```

**Global installation:**
```bash
# XDG config location (Linux/macOS)
mkdir -p ~/.config/opencode/skills
cp -r skills/$SKILL ~/.config/opencode/skills/

# Alternative global location
mkdir -p ~/.opencode/skills
cp -r skills/$SKILL ~/.opencode/skills/
```

### VS Code with GitHub Copilot

GitHub Copilot supports Agent Skills as of December 2025. Skills can be installed in multiple locations:

**Option 1: GitHub Skills directory (recommended)**
```
your-project/
├── .github/
│   └── skills/
│       ├── design-memo/
│       │   └── SKILL.md
│       └── dns-troubleshooter/
│           ├── SKILL.md
│           └── references/
│               └── spf.md
└── ... your code
```

**Option 2: Claude Skills directory (also supported)**

Copilot automatically discovers skills in `.claude/skills/`:
```
your-project/
├── .claude/
│   └── skills/
│       ├── design-memo/
│       └── dns-troubleshooter/
└── ... your code
```

**Note:** Ensure the `chat.useAgentSkills` setting is enabled in VS Code.

### Claude.app (Desktop)

Skills can be added to Claude.app by placing them in your user skills directory. Pick which skill(s) you want:

```bash
SKILL=design-memo            # or dns-troubleshooter
```

**macOS:**
```bash
mkdir -p ~/Library/Application\ Support/Claude/skills
cp -r skills/$SKILL ~/Library/Application\ Support/Claude/skills/
```

**Windows:**
```powershell
$SKILL = "design-memo"       # or "dns-troubleshooter"
mkdir -p "$env:APPDATA\Claude\skills"
Copy-Item -Recurse "skills\$SKILL" "$env:APPDATA\Claude\skills\"
```

**Linux:**
```bash
mkdir -p ~/.config/claude/skills
cp -r skills/$SKILL ~/.config/claude/skills/
```

## Using Skills

Once installed, skills are automatically available to Claude. Simply ask Claude to perform tasks related to the skill's domain:

**DNS Troubleshooter examples:**
- "Why am I getting NXDOMAIN for example.com?"
- "Check if my SPF record is configured correctly"
- "Compare what my local DNS says vs the authoritative server for mysite.com"
- "Are there any conflicting DNS records for api.example.com?"

**Design Memo examples:**
- "Write a design memo for the auth service migration."
- "Turn this plan into a Tufte-style HTML memo I can share."
- "Draft an architecture proposal for the new ingest pipeline as a design memo."

Claude will use the skill's knowledge and workflows to help.

## Evaluation Results

Skills are evaluated using [InspectAI](https://inspect.aisi.org.uk/). View the latest evaluation results at:

https://statik.github.io/skills/

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for information on creating your own skills, running evaluations, and development setup.

## License

See [LICENSE](./LICENSE) for details.
