# DUO

DUO gives your coding assistant a partner. You type one command in Claude Code or Codex; DUO opens a second assistant (Claude Code, Codex, Gemini CLI or Antigravity) in the same project, splits the work and cross-reviews it. Messages travel through [hcom](https://github.com/aannoo/hcom) by aannoo.

## Install on Windows

One command in PowerShell. No administrator rights needed.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/PardoJean/Duo_Skill/main/install.ps1 | iex"
```

You need at least two of `claude`, `codex`, `gemini` or `agy`, already signed in. The installer copies the skill for each one and installs hcom 0.7.31 if it is missing. Running it again updates DUO and keeps a backup of the previous `SKILL.md`.

## Use DUO

Open your assistant in your project as usual and type:

```text
/duo test
/duo Implement add(a, b) in add.py and have your partner write test_add.py
```

In Codex write `$duo` instead of `/duo`. In Windows Terminal the partner opens as a split pane in the same tab, like Alt+Shift+D, so you watch both models side by side. Elsewhere it opens in its own window. Either way you can answer its permission questions. Switch panes with Alt+arrow keys and close one with Ctrl+Shift+W.

Choose the partner by naming it first: `/duo codex ...`, `/duo claude ...` or `/duo gemini ...` (Gemini CLI, or Antigravity if Gemini CLI is absent). By default Claude Code pairs with Codex, and the others pair with Claude Code.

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
        loop While corrections are needed and the mode allows
            C->>P: ASIGNAR correction with review evidence
            P-->>C: ENTREGA with updated evidence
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

| Mode | When to choose it |
| --- | --- |
| `quick` | One small change with a read-only review |
| `standard` | Independent pieces with a known interface and checks |
| `deep` | A new interface or a decision that needs independent analysis |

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
