# DUO

DUO lets one Claude Code session and one Codex session collaborate in the same local project. One coordinates the work and the other takes an assignment or reviews a change. Both use the same skill. [hcom](https://github.com/aannoo/hcom) carries the messages between the two sessions.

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

Either CLI can coordinate. A reviewer checks work done by the other agent. When both make changes, each reviews the other's work.

## Install on Windows

You need Python 3 and signed-in installations of Claude Code and Codex CLI. Run the following from the directory containing `install.py`.

```powershell
python install.py
```

The installer copies the skill to `~/.claude/skills/duo/SKILL.md` and `~/.agents/skills/duo/SKILL.md`. If a destination contains a different version, compare it with this version and save any customizations before moving it aside and rerunning the installer. Use the skill paths printed by the installer to confirm where it was installed.

Install hcom separately if needed. With [uv](https://docs.astral.sh/uv/getting-started/installation/) available, run the following.

```powershell
uv tool install hcom
hcom --version
```

Open two new terminals in the same empty test directory. Start `hcom claude` in one and `hcom codex` in the other. In one session, enter `/duo test` in Claude Code or `$duo test` in Codex. A successful test reports the two verified sessions, their shared directory and the acknowledgment. The test only exercises the handshake.

If the skill does not appear, check both install paths and reopen the sessions. If the handshake fails, run `hcom list`, check both working directories and confirm that exactly one local peer is available. Review the installed command help if names or options differ.

## Use DUO

| Mode | When to choose it |
| --- | --- |
| `quick` | One small change with a read-only review |
| `standard` | Independent pieces with a known interface and checks |
| `deep` | A new interface or a decision that needs independent analysis |

For a full example in the test directory, enter this in Codex. In Claude Code use `/duo` in place of `$duo`.

```text
$duo standard Implement add(a, b) in add.py and write independent tests in test_add.py.
Give each session one file. Verify add(2, 3) == 5 and add(0, -1) == -1.
Cross-review both files and report the actual test result.
```

Omit the mode to let DUO choose. Use `status` to inspect the last verified state and `resume` to reconnect and continue an interrupted run. The original Spanish aliases `prueba`, `rapido`, `estandar`, `profundo`, `estado` and `continuar` also work.

## Local records

DUO may write a progress record under `.duo/` during authorized writing runs. Keep that directory and hcom logs out of commits. hcom keeps its own local activity data, and the assistants still use their configured model providers. See the [security notes](docs/SECURITY.md) for what may be shared.

To uninstall DUO, remove its two installed `SKILL.md` files after saving any customizations. If hcom was installed solely for DUO with uv, remove it separately with `uv tool uninstall hcom`.
