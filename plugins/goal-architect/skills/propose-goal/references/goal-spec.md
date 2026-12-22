# `/goal` Spec — What This Skill Relies On

This file records the facts about Claude Code's `/goal` command that this skill's behavior depends on. Read it before producing a condition. When something here turns out to be wrong or outdated, fix it here, in one place.

The authoritative source is the official documentation at <https://code.claude.com/docs/en/goal>. Fetch it when a question is not answered by this file.

## What `/goal` does

`/goal` registers a session-scoped completion condition. After a turn, a separate evaluation model reads the conversation and returns one of three verdicts, each with a short reason:

- **Not yet met** — Claude continues working and takes the reason as guidance.
- **Met** — the goal clears and control returns to the user. A condition that ends at its own limit, such as `or stop after 20 turns`, also counts as met, and the work may be unfinished.
- **Impossible** — the evaluator judged that the condition can never be satisfied. The goal clears and is recorded as failed, so a condition that contradicts itself or depends on something out of reach ends the run instead of looping.

The evaluation is skipped for a turn that ends while a subagent or a background shell command is still running, and happens at the end of the next turn with none running. If Claude answers the evaluator several turns in a row without using a tool, control returns to the user with the goal still set. A turn that fails on an error the user has to fix, such as a failed login or an exhausted credit balance, clears the goal; after other errors it stays set.

The goal lives only for the current session. `/clear` removes it. A goal that was still active when a session ended is restored on `--resume` or `--continue`; an achieved or cleared goal is not.

## The two facts that shape every condition

Two properties of the mechanism shape how a condition must be written.

The evaluator cannot run tools. It only reads what has already been surfaced in the conversation. A condition that depends on a fact the evaluator cannot observe in the transcript will never resolve, regardless of whether the fact is true. A goal must be writable as something Claude's own output can demonstrate within the transcript.

The evaluator is also a different model from the working model. It does not share the working model's accumulated context. It reads the condition as a literal statement and judges it against the visible evidence. Ambiguity in the condition becomes ambiguity in the stopping decision.

Goal-setting is a translation problem: take what the user wants in human terms and produce a sentence that a fresh, tool-less reader can judge from a transcript.

## Surface details

Checked against the docs for Claude Code 2.1.354, December 2026.

- The condition string can be up to **4,000 characters**.
- `/goal` with no argument shows the current state (active condition, how long it has run, turns evaluated, token spend, evaluator's most recent reason). If a goal was achieved or ended at its own limit earlier in the session, that condition and how it ended are shown instead.
- `/goal clear` removes an active goal. Aliases accepted: `stop`, `off`, `reset`, `none`, `cancel`.
- Non-interactive use: `claude -p "/goal <condition>"` runs the loop to completion in a single invocation. Ctrl+C interrupts it.
- Setting a goal does not change the permission mode. To let its turns run unattended, use auto mode; to bound the run, put a turn or time limit in the condition.
- The default evaluator is the "small fast model" for the session's provider (Haiku by default). Evaluation tokens are billed on that model.
- `/goal` requires the workspace to have accepted the trust dialog. It is unavailable when `disableAllHooks` is `true` after settings precedence applies, or when `allowManagedHooksOnly` is set in managed settings.

These surface details may shift between Claude Code releases. When something in this list contradicts behavior observed live, trust the live behavior and update the file.

## Adjacent mechanisms (not the same as `/goal`)

To avoid confusing them in user conversations:

- **`/loop`** runs a prompt on a time interval. `/goal` runs until a condition holds.
- **A custom Stop hook** also fires after every turn but lives in settings and applies across sessions. `/goal` is a session-scoped shortcut around the same hook mechanism.
- **Auto mode** approves tool calls within a turn but does not start new turns. `/goal` and auto mode compose: auto mode removes per-tool prompts, `/goal` removes per-turn prompts.

## When to consult the live docs

Re-fetch <https://code.claude.com/docs/en/goal> when:

- The user asks about a flag or behavior not covered here.
- A condition that should work according to this file does not resolve in practice.
- A Claude Code release notes mentions changes to `/goal`, hooks, the evaluator model, or auto mode.

Update this file when the live docs disagree with what is recorded above. Mechanism facts belong here, not in the constitution.
