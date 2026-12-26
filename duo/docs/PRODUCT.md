# DUO product scope

DUO is for people who already work with both Claude Code and Codex CLI and want a second agent to take an independent task or review a result in the same local project.

A user starts the run from either assistant. The coordinator connects to one verified peer, chooses a mode, defines when the work is done and assigns each editable file to one agent at a time. Both can work in parallel when their changes are independent. The coordinator reports the verified outcome or the specific blocker.

DUO runs with two open terminals and the existing model and permission settings. hcom handles transport. The skill has no background scheduler and does not manage model settings or start additional agents.

## Acceptance checks

- A handshake from either CLI confirms the two sessions and their shared directory.
- A two-file change passes the agreed tests, receives an independent review and reports the actual results.
- With the peer absent, the run reports the missing peer and performs no project work.
- An interrupted run checks the existing evidence and assigns only unfinished work after reconnecting.
