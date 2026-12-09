# Board & Ticket Templates

Use these templates inside `<qa_root>` (default: `docs/qa/<run-id>/`). Keep screenshot links **relative** so they render cleanly in VS Code, GitHub, and Markdown viewers.

---

## 1. `board.md` Template

```markdown
# QA Polish Report — <Feature / App Name>

- **Run ID**: `<run-id>`
- **Date**: `YYYY-MM-DD`
- **Target**: `<Platform(s) · Build/Commit · Themes Tested>`
- **Status**: `IN_PROGRESS` | `POLISHED` | `ESCALATED`
- **Rounds Completed**: `0 / 5`
- **Done-When Gate**: `0 open P0 / P1 / P2` + E2E smoke pass + automated checks green

## Test Charter (User Journeys)
1. [ ] **Journey 1**: <Describe end-to-end user story>
2. [ ] **Journey 2**: <Describe round-trip / edge case / dark mode story>

## Ticket Board

| ID | Severity | Type | Summary | Status | Round Opened | Round Verified | Ticket |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :--- |
| QA-001 | `P1-Bug` | Bug | Example: Saved badge stays grey on re-search | `OPEN` | R1 | — | [QA-001](./tickets/QA-001-saved-badge.md) |

## Round History
- **Round 1 (QA)**: Executed Journeys 1–2. Filed N tickets (`X P0`, `Y P1`, `Z P2`).
- **Round 1 (Dev)**: Fixed QA-001..QA-00N. Typecheck/Lint/Tests passing. Handed off `READY_FOR_QA`.
- **Round 2 (QA)**: Re-verified all tickets with fresh screenshots + regression sweep.

## Before / After Visual Gallery (Human Review)

### QA-001 — <Short Title> (`VERIFIED`)
| Before (QA R1) | After (QA Verified R2) |
| :---: | :---: |
| ![Before](./screenshots/r1-QA-001-before.png) | ![After](./screenshots/r2-verify-QA-001.png) |

> **What changed**: <1-sentence plain-language summary of the fix>

## Deferred `P3-Polish` Ideas (Optional for Human)
- <Idea 1 — why it might be nice, not blocking release>
```

---

## 2. Individual Ticket Template (`tickets/QA-NNN-<slug>.md`)

```markdown
# QA-NNN: <Concise User-Facing Title>

- **Severity**: `P0-Blocker` | `P1-Bug` | `P2-UI/UX` | `P3-Polish`
- **Type**: `Bug` | `UI/UX Enhancement`
- **Status**: `OPEN` | `IN_PROGRESS` | `READY_FOR_QA` | `VERIFIED` | `REOPENED` | `WONTFIX`
- **Platform / Theme**: `<e.g., Android Emulator · Dark Mode>`
- **Found in Round**: `R1`
- **GitHub Issue**: `N/A` (or `#123` if synced)

## User Impact
<Explain in 1–2 plain sentences why a real user notices or cares about this.>

## Reproduction Steps
1. <Step 1>
2. <Step 2>
3. <Step 3>

## Expected vs. Actual
- **Expected**: <Clear expected behavior or visual quality>
- **Actual**: <What actually happened / looked wrong>

## Before Evidence (QA)
![Before screenshot](../screenshots/r1-QA-NNN-before.png)

---

## Dev Resolution
- **Root Cause**: <Brief root cause>
- **Fix Summary**: <What changed + file paths / commit hash>
- **Automated Checks**: `<typecheck / lint / tests command + result>`
- **Dev After-Evidence**:
  ![Dev after screenshot](../screenshots/r1-dev-QA-NNN.png)

---

## QA Verification Log
- **Round 2** (`VERIFIED` / `REOPENED`): <What QA re-tested, including edge case check>
  ![QA verified screenshot](../screenshots/r2-verify-QA-NNN.png)
```

---

## 3. Optional GitHub Issue Sync Conventions

When `github_sync` is enabled:
- Create issue with title `[QA-NNN] <Title>` and labels matching severity/type (`bug` or `enhancement`, plus `qa-polish`).
- When moving to `READY_FOR_QA`, comment with Dev's root cause, commit hash, and evidence path/URL.
- Only close the GitHub Issue when QA marks the ticket **`VERIFIED`**, posting a closing verification comment.
- Note on images in GitHub Issues: `gh issue create` does not upload local binary PNGs directly. Either reference the committed repo branch path (e.g., `docs/qa/<run-id>/screenshots/...` via raw GitHub URL after push) or note the local visual gallery path in the issue body.
