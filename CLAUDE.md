# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

DUO is a skill that lets one coding agent (Claude Code, Codex, Gemini CLI or Antigravity) open a second one in the same project and split or cross-review work, with messages carried by [hcom](https://github.com/aannoo/hcom). Installation targets Windows. `docs/PRODUCT.md` defines scope and out-of-scope items (more than two agents, background peers, relay between machines, model settings outside `coop` and `audit`).

## Commands

There is no build or lint step and no test framework.

```powershell
# Tests (installer + pane launcher preflight)
powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_install.ps1

# Try the installer without touching the real profile or installing hcom
powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1 -ProfileDir <temp dir> -SkipHcom
```

The test file is one sequential script that stops at the first failed `Assert-That`; individual checks cannot be run on their own.

Without those two flags, `install.ps1` writes to the real user profile. Edits to `SKILL.md` in the repo do not affect a running agent until the installer is rerun from the clone and a new session is opened.

## Architecture

- **`SKILL.md` is the product.** It is the prompt and protocol (`DUO/1`) that both the coordinator and the partner follow: invocation parsing, the hcom connection sequence, modes, plan/execute workflows and the `.duo/<run-id>/status.md` run records. The PowerShell only distributes it and opens panes.
- **`install.ps1`** runs in two ways: from a clone (reads files next to the script) or through `irm | iex` (downloads them from raw `main`). Changes must work in both, and pushing to `main` is effectively a release. It copies to `.claude\skills\duo` and `.agents\skills\duo` (Codex and Gemini CLI), plus `.gemini\config\skills\duo` only when Antigravity is present. A differing installed file is backed up before being replaced.
- **`Split-DuoPane.ps1`** is used only by a Codex coordinator on Windows and is installed only under `.agents`. Without arguments it is a preflight check of the launch location; with `-LaunchScript` it opens the partner. It splits only when exactly one foreground Windows Terminal window with one tab can be identified, and otherwise throws; without `WT_SESSION` it opens a new window. The tests do not cover real splitting, so verify that by hand.

## Changes that span files

- **hcom version (`0.7.31`):** `install.ps1`, `README.md`, `docs/SECURITY.md`, `THIRD_PARTY_NOTICES.md`.
- **Commands, modes or aliases:** `SKILL.md` (frontmatter `description`, `argument-hint` and `short-description`, the examples block, the mode table) and the command table in `README.md`.
- **Behavior:** the acceptance checks in `docs/PRODUCT.md` and, if it affects permissions, data or writes, `docs/SECURITY.md`.
- **New distributed file:** download and copy logic in `install.ps1` plus an assertion in `tests/test_install.ps1`.
- **Default models for `coop` and `audit`:** defined in the table under **Cooperate and audit** in `SKILL.md`; `README.md` repeats them.
- The test matches the `Duo cannot locate the Codex pane` error text from `Split-DuoPane.ps1`.

## Invariants

- Protocol tokens stay in Spanish (`INVITAR`, `ACEPTO`, `ASIGNAR`, `ENTREGA`, ...) and messages keep the single-line, pipe-separated envelope.
- A paired run has exactly two agents (`audit` has no peer); the `coop` and `audit` auditor is a one-shot read-only process, not a third one. Never add flags that skip permissions or have the skill answer permission prompts.
- Scripts are launched with `powershell` (Windows PowerShell 5.1), so avoid PowerShell 7-only syntax.
- `.duo/` holds private run records; keep it out of commits.
