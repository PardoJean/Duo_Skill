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

Copy an example and replace the text in brackets (these are illustrations):

Plan with a review, in Claude Code:

```text
/duo codex plan [your idea]. Claude drafts the plan and Codex reviews it. Show me the result and wait for my approval before writing any project file.
```

Claude writes the code and Codex tests it, in Claude Code:

```text
/duo codex standard build [your idea]. Claude writes the code; Codex writes and runs tests only in tests/. Done when [expected behavior] passes.
```

Codex writes the code and Claude tests it, in Codex:

```text
$duo claude standard build [your idea]. Codex writes the code; Claude writes and runs tests only in tests/. Done when [expected behavior] passes.
```

Choose the partner by naming it first: `codex`, `claude` or `gemini` (Gemini CLI, or Antigravity if Gemini CLI is absent). By default Claude Code pairs with Codex, and the others pair with Claude Code.

## Who does what

- No tool has a fixed role. You can set the roles in your task.
- Each editable file has one owner at a time.
- DUO does not pause for your approval on its own. If you want to approve a plan first, say so in the task.
- If the partner should only run existing tests, say "only run the existing tests, do not edit files".

## What you will see

A new partner opens as a split pane in Windows Terminal (switch with Alt+arrow keys, close with Ctrl+Shift+W), or in its own window elsewhere. A reused session stays where it was. Answer any permission or folder trust question in that pane. At the end the coordinator reports the result, and the partner stays open.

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

Start the run from one session. It verifies the peer and waits for an acknowledgment before assigning work. Assignments name the files each agent may edit and the checks that will demonstrate success.

```mermaid
sequenceDiagram
    actor U as User
    participant C as Coordinator
    participant P as Collaborator
    U->>C: Start DUO with a goal
    C->>P: INVITAR with scope and mode
    P-->>C: ACEPTO
    C->>P: ASIGNAR with owned paths and acceptance check
    alt Work can be delivered
        P-->>C: ENTREGA with files and check results
        C->>C: Review the collaborator's work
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

Omit the mode to let DUO choose. Use `status` to inspect the last verified state and `resume` to continue an interrupted run. The Spanish aliases `prueba`, `rapido`, `estandar`, `profundo`, `estado` and `continuar` also work.

## If something fails

- The new window waits on a question (for example, whether you trust the folder): answer it there.
- `/duo` is not recognized: open a new session after installing.
- Nothing connects: run `hcom list` and `hcom status`.

## Local records and uninstall

DUO may write a progress record under `.duo/` during writing runs. Keep that directory out of commits. See the [security notes](docs/SECURITY.md).

To uninstall, delete the `skills/duo` folders under `.claude`, `.agents` and `.gemini/config` in your user profile. To remove hcom too, run `hcom hooks remove` and then delete `.local/bin/hcom.exe` (or `uv tool uninstall hcom` if you installed it with uv).

## Credits

Message transport: [hcom](https://github.com/aannoo/hcom) by aannoo, MIT license. See [third-party notices](THIRD_PARTY_NOTICES.md).
