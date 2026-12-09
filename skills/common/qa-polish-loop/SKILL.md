---
name: qa-polish-loop
description: >-
  Run an autonomous, user-perspective end-to-end QA and UI/UX polish loop across Web, Android, and iOS apps.
  A QA agent tests real user journeys, visually inspects screenshots for functional bugs and UI/UX defects,
  raises structured tickets with visual evidence, hands them off to a Dev agent to fix with after-evidence,
  and re-verifies every ticket until Done-When criteria are met (0 open P0/P1/P2 issues) with a Before/After
  human review report. Use whenever the user asks to QA an app from a real user's perspective, audit UI/UX
  with screenshots, run a QA-to-Dev bug-fix loop, or polish a feature until production-ready.
---

# QA Polish Loop (User-Perspective E2E QA ↔ Dev Fix Loop)

An autonomous, evidence-driven quality loop modeled after a picky real-world user paired with a disciplined engineer:

```text
  ┌─────────────────────────────────────────────────────────────────────┐
  │                        ORCHESTRATOR (You)                           │
  │  Owns: QA Run Board · Round Counter · Severity Gate · Final Report  │
  └───────────────┬─────────────────────────────────────▲───────────────┘
                  │ 1. Run E2E + Visual UX Audit        │ 4. Re-verify Fixes
                  ▼                                     │    (Fresh Screenshots)
  ┌───────────────────────────────┐     ┌───────────────┴───────────────┐
  │       QA AGENT (Read-Only)    │     │        DEV AGENT (Write)      │
  │ • Acts as real end-user       │     │ • Picks up OPEN / REOPENED    │
  │ • Tests Web / Android / iOS   │────▶│   tickets in priority order   │
  │ • Inspects screenshots        │ 2.  │ • Fixes root cause + tests    │
  │ • Files Bug/UX tickets + pics │     │ • Captures Dev after-evidence │
  │ • NEVER edits app code        │     │ • Marks READY_FOR_QA          │
  └───────────────────────────────┘     └───────────────────────────────┘
                  │
                  ▼ (Repeat until Done-When gate passes or max rounds hit)
        Human-Reviewable Before/After Visual Report (`board.md`)
```

---

## Core Principles

1. **User-First, Skeptical Mindset**: Test like a demanding first-time user AND a daily power user — never settle for "happy path didn't crash." Inspect every screenshot visually for contrast, clipping, overlap, copy/i18n bugs, state consistency, and ergonomics.
2. **Strict QA / Dev Role Separation**:
   - **QA Agent MUST NOT edit application source code.** Its only write targets are the QA run folder (`tickets/`, `screenshots/`, `board.md`).
   - **Dev Agent MUST NOT mark tickets `VERIFIED`.** Dev moves tickets to `READY_FOR_QA` with after-fix screenshots and test results; only QA can mark `VERIFIED` after independent re-testing.
   - If your host tool supports subagents (e.g., Antigravity `invoke_subagent`, Claude Code Agent tool), spawn dedicated **QA** and **Dev** subagents per round. If running single-agent, enforce strict phase separation with fresh re-verification screenshots.
3. **Visual Proof Is Mandatory**: Every raised ticket MUST include a **Before** screenshot (or screen recording). Every verified fix MUST include a **QA-captured After** screenshot. Never close a UI/UX ticket based only on unit tests or code inspection.
4. **Cross-Tool & Cross-Platform**: Works in Antigravity, Claude Code, and OpenCode across Web, Android Emulator, and iOS Simulator.

---

## Quick Configuration (Optional Overrides)

Defaults work out-of-the-box with zero config:

| Setting | Default | Description |
| :--- | :--- | :--- |
| `qa_root` | `docs/qa/<run-id>` | Local workspace folder for `board.md`, `tickets/`, `screenshots/` (use agent artifact dir if user asks not to touch the repo) |
| `max_rounds` | `5` | Maximum QA ↔ Dev iterations before escalating remaining items to human |
| `blocking_severities` | `P0`, `P1`, `P2` | Severities that must reach `0 OPEN` before Done-When passes (`P3` is logged as optional polish unless user requests strict polish) |
| `github_sync` | `false` | Set `true` (or user mentions "GitHub issues") to mirror tickets & updates via `gh` CLI |
| `platforms` | Auto-detect | `web`, `android`, `ios`, or multiple |
| `themes` | Auto-detect | Always test both **Light** and **Dark** mode if the app supports theming |

---

## Step 0: Preflight & Environment Setup

1. **Identify Scope & User Journeys**:
   - Determine what features/flows to test (either user-specified journeys or all primary user flows discovered from routes/screens/README).
   - Write a concise **E2E Test Charter** covering:
     - Core end-to-end journeys (e.g., search → select → bookmark → clear → re-search)
     - Secondary states (empty, loading, error, offline/boundary, dark mode, small viewport)
2. **Detect Platform & Start Runtime**:
   - Load [Platform Drivers](./references/platform-drivers.md) for concrete setup & screenshot/interaction commands (Web Playwright/Browser, Android Emulator `adb`, iOS Simulator `xcrun simctl`).
   - Confirm the target app is built, running, and reachable, and that you can successfully capture a test screenshot before starting Round 1.
3. **Initialize the QA Run Directory**:
   - Run the scaffold helper:
     ```bash
     bash <skill-dir>/scripts/init_qa_run.sh "<run-slug>" "<target-qa-root>"
     ```
     (e.g., `docs/qa/2026-12-09-checkout-polish`). This creates `board.md`, `tickets/`, and `screenshots/`.
   - If the repo should not commit scratch QA outputs, ask or check `.gitignore` (or store in the agent's artifact directory when requested).

---

## The Autonomous QA ↔ Dev Loop

Repeat for `round = 1 .. max_rounds`:

### Phase A — QA Exploration & Visual Audit (QA Agent)

Load [UX Audit Checklist](./references/ux-audit-checklist.md) and [Ticket Templates](./references/ticket-template.md).

1. **Execute E2E Journeys as a Real User**:
   - Walk through every journey in the Test Charter end-to-end on the live running app.
   - Do NOT rely solely on accessibility trees or DOM text — **capture and visually read screenshots** at every key screen and state transition into `screenshots/r<round>-<step>.png`.
   - Test round-trip & edge scenarios explicitly:
     - **State persistence / re-entry**: Save/bookmark/mutate state → navigate away or clear → return or re-search → verify UI reflects saved state accurately.
     - **Theme & contrast**: Toggle Light ↔ Dark mode if supported; verify status bars, placeholders, pills, badges, borders, and map/image overlays remain legible.
     - **Boundary conditions**: Empty results, past-cutoff/expired items, long localized strings, rapid taps, back navigation.
2. **Verify Previously Fixed Tickets (Round ≥ 2)**:
   - For every ticket in `READY_FOR_QA`:
     - Reproduce the exact original scenario AND try a nearby edge case (e.g., adjacent stop, alternate viewport, dark mode).
     - Capture a fresh verification screenshot `screenshots/r<round>-verify-QA-NNN.png`.
     - Visually inspect the screenshot:
       - If genuinely fixed with no regressions → set Status to **`VERIFIED`**, append QA verification note + screenshot link.
       - If still broken, partially fixed, or introduced a visual regression → set Status to **`REOPENED`**, append exact failure details + new screenshot.
3. **Raise New Tickets for Any Defect or UI/UX Gap**:
   - Create `tickets/QA-NNN-<slug>.md` using [Ticket Templates](./references/ticket-template.md) for every distinct bug or UI/UX deficiency found.
   - Assign honest severity:
     - **`P0-Blocker`**: Crash, blank screen, data loss, core flow unusable.
     - **`P1-Bug`**: Functional bug, wrong data/state, broken button, failed persistence, wrong localized copy.
     - **`P2-UI/UX`**: Unreadable contrast, overlapping elements, cluttered/confusing layout, missing visual affordance, awkward placement/ergonomics, broken dark mode.
     - **`P3-Polish`**: Minor subjective visual refinement or nice-to-have micro-interaction.
   - Every ticket MUST include: repro steps, expected vs. actual, and at least one **Before** screenshot embedded via relative path (`../screenshots/...`).
4. **Update `board.md`** (and optionally sync to GitHub Issues via `<skill-dir>/scripts/sync_github_issue.sh` if `github_sync` is enabled).

---

### Phase B — Check the Done-When Gate

Evaluate the board immediately after Phase A:

- **PASS (Exit Loop → Go to Final Report)** when **ALL** are true:
  1. `0` tickets in `OPEN`, `IN_PROGRESS`, `READY_FOR_QA`, or `REOPENED` for severities `P0`, `P1`, and `P2`.
  2. All core E2E journeys in the Test Charter passed in the latest round with fresh visual evidence.
  3. Automated checks (`typecheck`, `lint`, `test`) are passing.
- **ESCALATE (Stop Loop → Ask Human)** if:
  1. `round >= max_rounds` and blocking tickets remain, OR
  2. Any single ticket has been `REOPENED` **twice** without converging, OR
  3. A ticket requires a major product/architecture decision not inferable from the codebase.
- **CONTINUE (Proceed to Phase C)** otherwise.

---

### Phase C — Dev Pickup & Evidence Submission (Dev Agent)

1. **Triage & Pick Up**:
   - Read all `OPEN` and `REOPENED` tickets (`P0` → `P1` → `P2`, plus `P3` if quick wins or requested).
   - Mark picked-up tickets `IN_PROGRESS` on `board.md`.
   - Batch closely related tickets (e.g., same component or theme tokens) cleanly so fixes stay cohesive.
2. **Fix Root Causes Properly**:
   - Inspect the codebase and fix underlying causes (avoid brittle one-off hacks).
   - Add or update unit/integration tests covering each `P0`/`P1` bug fix so it cannot regress.
3. **Run Automated Verification**:
   - Run the project's typecheck, linter, and test suite. All must pass before handoff.
4. **Capture Dev After-Evidence**:
   - Reload/rebuild the running app and capture a post-fix screenshot `screenshots/r<round>-dev-QA-NNN.png` proving the fix works visually.
5. **Hand Off to QA**:
   - Update each fixed ticket with:
     - Root cause & changed files (or commit hash)
     - Automated test results
     - Embedded Dev after-evidence screenshot
     - Status → **`READY_FOR_QA`**
   - Update `board.md` (and sync GitHub Issue comment if `github_sync` is enabled).
6. Increment `round` and return to **Phase A** for independent QA re-verification!

---

## Final Deliverable: Human Review Visual Report

When the loop finishes (either **Polished / Done-When Met** or **Escalated**), finalize `board.md` and present a concise summary to the user containing:

1. **Overall Verdict**: `POLISHED` (0 open P0/P1/P2 across N rounds) or `NEEDS HUMAN INPUT` (list remaining blockers).
2. **Clickable Links**: Link directly to `board.md` and individual tickets/screenshots.
3. **Before vs. After Visual Gallery** (embedded in `board.md` — use carousel or side-by-side table so a human can visually scan every fix in under a minute).
4. **Deferred `P3-Polish` Ideas**: Optional suggestions the human can choose to tackle next.
5. **Optional GitHub Sync Summary**: Issue URLs if `github_sync` was enabled.

> **Tip for long/thorough runs**: In Antigravity, pair this skill with `/goal` so the agent keeps iterating autonomously until the Done-When gate passes.

---

## Reference Files

- [Platform Drivers (Web / Android / iOS)](./references/platform-drivers.md)
- [Real-User UI/UX Audit Checklist](./references/ux-audit-checklist.md)
- [Board & Ticket Templates](./references/ticket-template.md)
- [Scaffold QA Run Script](./scripts/init_qa_run.sh)
- [Optional GitHub Issue Sync Script](./scripts/sync_github_issue.sh)
