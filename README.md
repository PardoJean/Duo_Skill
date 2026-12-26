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

From Codex CLI on Windows, DUO opens its partner beside Codex in the same Windows Terminal tab, like `Alt+Shift+D`. Keep a single Windows Terminal window with one identifiable tab in focus for automatic splitting. If DUO cannot identify the tab, it stops before launching a partner. Start Codex CLI from Windows Terminal to use this flow.

Other coordinators open a split pane in Windows Terminal or use their default terminal elsewhere. Switch panes with Alt+arrow keys and close a pane with Ctrl+Shift+W. Answer any permission or folder trust question in the partner's pane. The partner stays open after the run.

## How it works

```mermaid
flowchart LR
    User["User gives a task to either session"]
    Claude["Claude Code"]
    Codex["Codex"]
    Transport["Local hcom transport"]
    Project["Shared project directory"]
    User --> Claude
    User --> Codex
    Claude <-->|Directed DUO messages| Transport
    Transport <-->|Directed DUO messages| Codex
    Claude --- Project
    Codex --- Project
```

Start the run from one session. It verifies the peer and waits for an acknowledgment. In a plan run, the coordinator drafts the plan and uses `REVISAR` to get feedback before presenting it. In an execution run, the assignments below name the files each agent may edit and the checks that will demonstrate success.

```mermaid
sequenceDiagram
    actor U as User
    participant C as Coordinator
    participant P as Collaborator
    U->>C: Start DUO with a goal
    C->>P: INVITAR with scope and mode
    P-->>C: ACEPTO
    C->>P: ASIGNAR with owned paths and acceptance check
    opt The coordinator has independent work
        C->>C: Start it while the collaborator works
    end
    alt Work can be delivered
        P-->>C: ENTREGA with files and check results
        C->>C: Review the collaborator's work and check the combined result
        opt The coordinator also changed files
            C->>P: REVISAR
            P-->>C: APROBADO or CORREGIR
        end
        loop While a correction is needed and the mode allows
            alt The collaborator owns the files
                C->>P: ASIGNAR correction with evidence
                P-->>C: ENTREGA
                C->>C: Check again
            else The coordinator owns the files
                C->>C: Fix
                C->>P: REVISAR
                P-->>C: APROBADO or CORREGIR
            end
        end
        alt Checks and reviews pass
            C->>P: FIN
            C-->>U: Report the verified result
        else An acceptance criterion remains open
            C-->>U: Report the unresolved criterion
        end
    else Work is blocked
        P-->>C: BLOQUEO with the missing step
        C-->>U: Report what is needed to continue
    end
```

Either assistant can coordinate. A reviewer checks work done by the other agent. When both make changes, each reviews the other's work.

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
