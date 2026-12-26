# DUO product scope

DUO is for people who use Claude Code, Codex, Gemini CLI or Antigravity and want a second agent to take an independent task or review a result in the same local project.

A user types one command in an open session. That session coordinates: it opens at most one peer (or reuses a living one in the same directory), chooses a mode, defines when the work is done and assigns each editable file to one agent at a time. The coordinator reports the verified outcome or the specific blocker.

The peer is visible and keeps its normal permissions. With Codex on Windows, DUO splits the identifiable Windows Terminal tab or opens a dedicated Windows Terminal window when Codex is running outside it. Other coordinators use their existing terminal behavior. hcom handles transport.

Out of scope: more than two agents, background peers, relay between machines, model settings. Installation targets Windows.

## Acceptance checks

- One command installs or updates DUO.
- `/duo` or `$duo` with no task or action shows usage examples in the user's language and runs no hcom command.
- `/duo test` connects and reports both sessions without the user opening a terminal or running hcom.
- With Codex CLI in a single identifiable Windows Terminal tab, `$duo claude test` opens Claude in that tab. An ambiguous tab blocks launch.
- From Codex outside Windows Terminal, `$duo claude test` opens Claude in a dedicated Windows Terminal window.
- A plan proposes owners and checks, receives peer review, and leaves the project tree untouched. Execution starts in a new run only after the user authorizes it.
- In a two-file feature-and-tests run, both owners start before either delivers. Their changes stay within their assigned paths, pass the integrated tests and receive independent review. The coordinator reports each delivery and its verified results.
- If the peer cannot start, the run reports why and performs no project work.
- An interrupted run checks the existing evidence and assigns only unfinished work after reconnecting.
