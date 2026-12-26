# DUO

DUO gives your coding assistant a partner. You type one command in Claude Code or Codex; DUO opens a second assistant (Claude Code, Codex, Gemini CLI or Antigravity) in the same project, splits the work and cross-reviews it. Messages travel through [hcom](https://github.com/aannoo/hcom) by aannoo.

## Start here

1. **Install** (Windows). Run this in PowerShell, no administrator rights needed:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/PardoJean/Duo_Skill/main/install.ps1 | iex"
   ```

2. **Open** a new Claude Code or Codex session in your project folder.
3. **Test** it: type `/duo test` in Claude Code, or `$duo test` in Codex. DUO reports both session names, their shared folder and the partner's `ACEPTO` reply.

You need at least two of `claude`, `codex`, `gemini` or `agy`, already signed in. The installer copies the skill for Claude Code, Codex and Gemini CLI (and Antigravity if present) and installs hcom 0.7.31 if it is missing. Running it again updates DUO and, if the skill changed, keeps a backup of the previous `SKILL.md`.

## Use DUO

The session where you type coordinates. It reuses a compatible session already open in that project, or opens one for you.

### Everyday tasks

**Build a feature and its tests together.** Agree on the behavior first. Codex implements while Claude writes tests, then DUO runs the tests on the combined result.

```text
$duo claude standard Add CSV export. Codex implements it; Claude writes tests in tests/. Check that commas and quotes survive a round trip.
```

**Fix a bug from a reproducible case.** Claude investigates while Codex prepares a minimal test. Verify it fails on the original behavior and passes with the fix.

```text
/duo codex standard Fix CSV exports that drop quoted fields. Claude investigates the cause; Codex writes a regression test in tests/.
```

**Evaluate an idea before building.** Both agents analyze it in parallel. Codex combines their findings into a reviewed plan for your decision.

```text
$duo claude plan deep Evaluate CSV export. Codex checks requirements; Claude compares approaches and identifies edge cases.
```

Choose the partner by naming it first: `codex`, `claude` or `gemini` (Gemini CLI, or Antigravity if Gemini CLI is absent). By default Claude Code pairs with Codex, and the others pair with Claude Code.

## Who does what

- Set the roles in your task or let DUO choose. It uses `standard` for execution when both agents can start independently. Each editable file has one owner at a time.
- A `plan` or `planificar` run shows the tasks, proposed owners, expected files and checks after review. Both sessions work in read-only mode. To execute the reviewed plan, tell the coordinating session to implement it. Direct execution requests can start immediately.
- If the partner should only run existing tests, say "only run the existing tests, do not edit files".

## What you will see

From Codex CLI in Windows Terminal, DUO opens its partner beside Codex in the same tab. Keep a single Windows Terminal window with one tab in focus for automatic splitting. If DUO cannot identify that tab, it stops before launching a partner. From Codex outside Windows Terminal, DUO opens a dedicated Windows Terminal window for the partner.

Other coordinators open a split pane in Windows Terminal or use their default terminal elsewhere. Switch panes with Alt+arrow keys and close a pane with Ctrl+Shift+W. Answer any permission or folder trust question in the partner's pane. The partner stays open after the run.

## How it works

### Two sessions, one project

```mermaid
flowchart LR
    Goal(["Your task"]) --> Duo
    subgraph Duo["Shared project"]
        direction LR
        Lead["Coordinator"] <-->|Local hcom messages| Peer["Partner"]
    end

    classDef goal fill:#dbeafe,stroke:#60a5fa,color:#172554,stroke-width:1.5px
    classDef lead fill:#ede9fe,stroke:#8b5cf6,color:#2e1065,stroke-width:1.5px
    classDef peer fill:#d1fae5,stroke:#10b981,color:#064e3b,stroke-width:1.5px
    class Goal goal
    class Lead lead
    class Peer peer
    style Duo fill:transparent,stroke:#94a3b8,stroke-width:1px
```

The session where you start Duo coordinates. It verifies the partner and waits for an acknowledgment. Either Codex or Claude Code can take that role.

### What working in parallel looks like

```mermaid
flowchart TD
    Goal(["Add CSV export"]) --> Agree["Agree on the CSV format and test cases"]
    Agree --> Codex["Codex implements the exporter"]
    Agree --> Claude["Claude writes tests for commas and quotes"]
    Codex --> Verify["Run the tests and review the changes"]
    Claude --> Verify
    Verify --> Report(["Report results and open issues"])

    classDef goal fill:#dbeafe,stroke:#60a5fa,color:#172554,stroke-width:1.5px
    classDef lead fill:#ede9fe,stroke:#8b5cf6,color:#2e1065,stroke-width:1.5px
    classDef peer fill:#d1fae5,stroke:#10b981,color:#064e3b,stroke-width:1.5px
    class Goal,Report goal
    class Codex lead
    class Claude peer
```

For a plan, both sessions work in read-only mode and the partner reviews the proposal before you decide whether to execute it. The [DUO protocol](SKILL.md) covers the internal messages, correction rounds, and blocked runs.

| Mode | When to choose it | Correction rounds |
| --- | --- | --- |
| `quick` | One small change with a read-only review | At most 1 |
| `standard` | Independent pieces with a known interface and checks | Up to 2 |
| `deep` | A new interface or a decision that needs independent analysis | Up to 2 |

Omit the depth to let DUO choose. Use `status` to inspect the last verified state and `resume` to continue a recorded writing run. The Spanish aliases `prueba`, `rapido`, `estandar`, `profundo`, `estado` and `continuar` also work.

## If something fails

- The new window waits on a question (for example, whether you trust the folder): answer it there.
- `/duo` is not recognized: open a new session after installing.
- Nothing connects: run `hcom list` and `hcom status`.

## Local records and uninstall

DUO may write a progress record under `.duo/` during writing runs. Keep that directory out of commits. See the [security notes](docs/SECURITY.md).

To uninstall, delete the `skills/duo` folders under `.claude`, `.agents` and `.gemini/config` in your user profile. To remove hcom too, run `hcom hooks remove` and then delete `.local/bin/hcom.exe` (or `uv tool uninstall hcom` if you installed it with uv).

## Credits

Message transport: [hcom](https://github.com/aannoo/hcom) by aannoo, MIT license. See [third-party notices](THIRD_PARTY_NOTICES.md).
