# Agent Skills

Cross-tool Agent Skills repository compatible with:
- **Antigravity** (`~/.gemini/config/skills/`)
- **Claude Code** (`~/.claude/skills/`)
- **OpenCode** (`~/.config/opencode/skills/`)
- **Universal Agent Skills standard** (`~/.agents/skills/`)

## Folder Structure (Work vs Personal)

```text
skills/
├── personal/   # Personal life skills (e.g., travel-planner)
├── work/       # Work-specific skills
└── common/     # Shared skills installed on both personal & work machines
```

## Security & Privacy Design
- **Zero secrets in Git**: Personal emails, folder IDs, contacts, API keys, and tokens are **never** stored in `SKILL.md` or committed to this repo.
- **Template + Local Config**: Skills that need personal settings provide a tracked `config.example.yaml` and read a gitignored `config.local.yaml`.
- **First-Run Auto-Init**: On a new machine, the first time you use a skill whose `config.local.yaml` does not exist yet, the agent automatically prompts you to initialize it locally.

## Quick Setup on a New Machine

```bash
git clone <your-repo-url> ~/git/agent-skills
cd ~/git/agent-skills
chmod +x install.sh

# Choose which profile to install on this machine:
./install.sh personal   # Installs common + personal skills
./install.sh work       # Installs common + work skills
./install.sh all        # Installs everything (default)
```

### How `install.sh` Handles Existing Skills (Safe by Default)
`install.sh` creates **per-skill symlinks** rather than overwriting your entire `skills/` folder:
- **Other existing skills (different names)**: Untouched — they coexist side-by-side.
- **Same-name real folder**: Never deleted or overwritten blindly — moved safely to `~/.agent-skills-backups/<timestamp>/<skill-name>` before creating the symlink.
- **Same-name symlink**: Skipped if already pointing to this repo; updated if pointing elsewhere.
- **Broken symlinks from this repo**: Automatically cleaned up when a skill is moved or renamed.

## Included Skills

| Category | Skill | Description | Local Config? |
| :--- | :--- | :--- | :--- |
| `common` | `qa-polish-loop` | Autonomous dual-agent user-perspective E2E QA & UI/UX polish loop (Web/Android/iOS) with screenshot tickets, Dev fixes, QA re-verification, and a Before/After visual review board (optional GitHub Issues sync). | No (optional overrides) |
| `personal` | `travel-planner` | Plans multi-day itineraries from Google Maps list URLs + flight numbers and exports formatted Google Sheets. | Yes (`config.local.yaml`, auto-init on first run) |

## Adding a New Skill
1. Create `skills/<personal|work|common>/<skill-name>/SKILL.md` with YAML frontmatter (`name`, `description`).
2. Keep instructions tool-agnostic (reference scripts/configs relative to the skill directory).
3. If personal settings or secrets are needed, add `config.example.yaml` and instruct the agent to initialize `config.local.yaml` in **Step 0**.
4. Re-run `./install.sh personal`, `./install.sh work`, or `./install.sh all`.
