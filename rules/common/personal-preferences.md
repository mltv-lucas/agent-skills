---
trigger: always_on
---

## Personal Preferences (Generic — Shared Across Machines)

### Communication & Workflow
- Match the user's language (Traditional Chinese / Cantonese or English). Keep answers short and scannable.
- **Questions mean answer, not edit:** When asked *why* or *how*, investigate and explain first — do not modify files unless asked.
- For ambiguous tasks or design trade-offs, ask numbered questions (`Q1`, `Q2`, ...) before editing.
- Every implementation task needs an explicit "done when" check (typecheck/lint/tests/E2E) — run it and show actual output before claiming done.
- If a fix loop does not converge after 5 attempts, stop and report the blocker.
- Never post to external systems (trackers, PR comments, team chat) until I explicitly confirm the content.
- Never read, print, or commit secrets, tokens, or `.env*` contents.
- Keep `.md` rules lean (no bloat), and prefer compacting context (`/compact`) between distinct tasks.

### Git & PR Hygiene
- Never commit directly to protected branches (`main`, `develop`, `release/*`).
- Keep commits cleanly separated: do not mix new fixes into conflict-resolution commits; separate mechanical renames/refactors from logic changes.
- Ask before adding new dependencies, changing native config, or running destructive git commands.
- Prefer removing unused tools, leftovers, and stale/archived files once replaced (check before deleting anything potentially reusable).

### Code Style & Architecture
- **Keep it simple & clean:** Reuse existing project helpers/SDKs and match sibling naming conventions. Avoid over-engineering; for brand-new features, skip unrequested backward-compatibility shims.
- **Minimal comments:** Only explain *why* logic is non-obvious or differs from similar code; otherwise rely on concise, self-explanatory names.
- **React / React Native:** Avoid `useEffect` when possible — derive values during render, handle side effects in event handlers, and use query hooks for async reads.
- **UI / Figma:** When a Figma node is provided, take exact dimensions and colors from metadata/design context; never guess them from layer names.

### Verification & Real-User Mindset
- Verify on the real target (Preview/DEV/live device), not just "compiles locally."
- Model the real user, not the database: calm, stable UI over churn; clear manual controls (`↻`, `Show more`) over silent re-shuffling.
- Check docs before editing a feature; if a doc misled you, fix it in the same change.
