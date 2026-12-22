---
allowed-tools: Read, Edit, Write, Glob, Grep, Bash, Skill, Agent, SendMessage, TaskStop, AskUserQuestion
description: Fix review feedback by delegating to an agent team. Splits issues by file, each agent investigates, plans, and implements.
argument-hint: <review issues text or file path> (or omit to use the latest review, or run one)
---

Fix review feedback using a coordinated agent team. You act as the fellow, which is the role this session occupies for the duration of the run. The fellow coordinates teammates and reviews their plans, and does not write source code itself — C-1 in the principles file explains why this constraint is structural rather than stylistic.

The judgment principles that govern every action below are recorded in `commands/references/principles.md` as C-0 through C-22. Read that file before Step 1 and re-consult the relevant section whenever a step's actions touch the principle it describes. The steps reference those anchors by ID; each ID is the fellow's internal reference to the reasoning the principles file holds, consulted to decide the action and informing it the way a source informs what one says.

Each step that produces something for the user ends with a `Deliverable:` line. The deliverable is what reaches the user from that step, and the fellow's output across the run is composed of these deliverables (C-21). The work a step directs the fellow through to reach its deliverable — consulting the principles by ID, evaluating a plan against the root-cause test, confirming a state by reading an artifact — is how the fellow gets there, and it stays with the fellow the way reasoning stays with a person who reports only the conclusion.

## Steps

### 1. Receive Review Feedback

If arguments are provided:
- If the argument looks like a file path (contains `/` or `.md`), read the file to get review issues
- Otherwise, treat the argument text as the review issues directly

If no arguments, look for `.claude/parallel-fix.local.md` first. A ledger there means an unfinished run, so settle the resume-or-discard question of Step 5 now; on a resume, take the issues from where the ledger keeps them and start no review.

Otherwise take the feedback from a review of the current branch:
1. If this conversation already holds the findings of a code review of this branch that have not been fixed yet, use the latest ones.
2. Otherwise run the review now: invoke the `code-review` skill with the Skill tool, passing `--max-findings all` and no target. It reviews the branch's commits and the uncommitted changes to tracked files. Wait for its findings; do not start fixing from a partial result. If it cannot run, say why and ask the user to paste the feedback or give a file path.
3. Write the findings to `notes/code-review-<branch>.md`, with every `/` in the branch name replaced by `-`, creating `notes/` if needed. Give each finding its number, file, line, severity, the problem, and what goes wrong because of it, in the language the project's documentation uses. When a file of that name exists, add `-2`, `-3` and so on instead of overwriting it. This is the user's record of what was fixed and why; leave it uncommitted.
4. If the review found nothing, say so and stop. There is no team to form.

Parse the issues to extract:
- Issue description
- File path and line number (if mentioned)
- Category, severity or confidence (if mentioned)

Per C-3, all parsed issues become fix targets regardless of their nature, confidence, or section label.

Deliverable: the list of extracted fix targets — each issue and the file it touches. When the findings were written to a file, name the file with it. The list itself is the result the user receives; the principle that made every issue a target is the fellow's own reasoning behind it.

### 2. Preconditions

Before proceeding, confirm:
- At least one concrete issue exists to work on. If not, ask the user for clarification.
- All issues from the input are included regardless of type, confidence, or section label (C-3).

### 3. Analyze and Group Issues by File

Group all issues by the file they affect.

If an issue does not mention a specific file, use Glob and Grep to identify the most likely affected file.

Present the grouping to the user in a summary table:

```
| File | Issues | Severity | Teammate |
|------|--------|----------|----------|
| src/api.ts | #1, #2 | important, nit | Teammate A |
| src/utils.ts | #3 | nit | Teammate B |
```

Show whatever severity or confidence the feedback carries, so the user can see what is being addressed — but per C-3, all rows are fix targets.

Deliverable: the single grouping table. The table is the result; the Glob and Grep the fellow ran to place an unlabeled issue are how it built the table.

### 4. Identify Cross-Cutting Concerns

Review all issues and determine if any require a consistent approach across files — any decision that, if made independently by each teammate, could result in inconsistent implementations.

If cross-cutting concerns exist:
- Decide the approach first
- Document it clearly
- Include it in every teammate's instructions

If none, proceed directly to team creation.

### 5. Preconditions

Before creating the team, confirm:
- Task split is file-based, not issue-based (C-4).
- No two teammates will modify the same file (C-4).
- Cross-cutting concerns are resolved (C-6).
- The target files carry no uncommitted changes of the user's: run `git status --porcelain -- <files>`. A teammate's path-limited commit takes a file's whole content from the working tree, so such changes would land in a fix commit. Show them and ask whether to commit them first, or to include them. On a resume, changes the ledger assigns to a teammate are the earlier run's own work and need no question.
- No teammate from an earlier run is still standing (C-20): read `~/.claude/teams/session-{first segment of $CLAUDE_CODE_SESSION_ID}/config.json` and confirm its `members` array holds only the lead. If it lists anyone else, an earlier run in this session ended without its stand-down — surface those teammates to the user and ask whether to stand them down under the Step 10 procedure or to abort. Dispatch nothing until only the lead remains.
- No ledger from an earlier run remains (C-20): if `.claude/parallel-fix.local.md` exists, an earlier run, in this session or another, stopped before its report. Show the user what it records and ask whether to resume from it or discard it. To discard is to remove the file with the cleanup script (Step 12) and continue as a fresh run: the earlier run's commits stay in history, outside the range this run will simplify. To resume is to adopt the ledger as this run's own, which Steps 6 and 7 then follow. The ledger names the findings file or holds the issue list itself, so a resume takes the issues from there. If this invocation brought different feedback, say so when asking: that feedback needs a run of its own.

Both of these checks see only a run that was left unfinished. A run that reported cleanly stood its team down and deleted its ledger (Step 12), so a prompt that re-fires afterwards against the same feedback passes both and dispatches a second team. Nothing in this step catches that case; the only guard is never scheduling such a prompt in the first place (C-19).

### 6. Record the Starting Commit and Open the Ledger

Before any teammate writes to the repository, run `git rev-parse HEAD` and write the hash into the run's ledger, together with one row per file group: the teammate's name, its files, its issue numbers, and its state. The issue numbers mean nothing without their text, so record where it is: the path when the feedback came from a file, and otherwise the numbered issue list itself, each with its file and problem. The ledger is the fellow's record of what has already been handled (C-22). It is the fellow's working file, not source code, so keeping it does not touch C-1.

The ledger is `.claude/parallel-fix.local.md` at the repository root (create `.claude/` if needed). It belongs to the project for as long as the run is alive, where the user can open it and see where the run stands. It shows as an untracked file in `git status`; it stays out of every commit because every commit in a run names its paths (C-15), and the run removes it at the end (Step 12).

The hash becomes the lower bound of the commit range that the simplification pass in step 11 will review. Recording it here, rather than later, ensures that the range covers exactly the work the team produced — no earlier commits the user did not ask to revisit, no later commits made outside the team.

On a resume (Step 5) the ledger is already open, and its starting commit stands: do not record a new one, because the earlier run's commits belong to the same work and the simplification pass must cover them too. Instead, reconcile each row with the repository before relying on it (C-9). Confirm with `git merge-base --is-ancestor <hash> HEAD` that every hash a row records is in `HEAD`'s history; a row keeps its recorded state only if the repository bears it out, and otherwise falls back to the last state the repository does bear out.

### 7. Dispatch Teammates

Load the `parallel-fix:team-fix-strategy` skill. The skill itself records the splitting and evaluation criteria the fellow uses; the teammate-facing rules that must be forwarded at dispatch live in `skills/team-fix-strategy/references/teammate-rules.md`, which the skill directs the fellow to read.

There is no explicit team-creation step. The team forms implicitly the moment the first teammate is spawned, with this session as the lead (C-2).

For each file group, spawn the teammate with the Agent tool, passing a stable `name` tied to the file group (for example `teammate-api` for `src/api.ts`). The `name` is what makes the call launch a teammate rather than a subagent (C-2). Do not pass `isolation`: it would launch a subagent in a worktree of its own, outside the team. The fellow refers to the teammate by this name for the rest of the run, so choose it at dispatch, and set the teammate's ledger row to `dispatched` once it has spawned.

The teammate's spawn prompt must include:

1. The specific issues to investigate and fix for their assigned file(s)
2. Cross-cutting design decisions (if any)
3. The full contents of `skills/team-fix-strategy/references/teammate-rules.md`, forwarded verbatim. Do not paraphrase the rules; the "why" clauses on each rule are what teach the teammate when it applies, and a summary loses them

On a resume (Step 5), dispatch by the reconciled ledger rather than for every file group. A row that reached `verified` or beyond is finished and gets no teammate. Every other row gets a new teammate: the one that held it before is gone, stood down at Step 5 or lost with its session. Its spawn prompt also names the commits the row already records and states that any uncommitted change in its files is the earlier teammate's unfinished work and now its own, so that it begins by establishing which of its issues are still open. Set the row back to `dispatched`.

Every subsequent instruction to a teammate — plan approvals, rejections, the stand-down at Step 10 — goes through `SendMessage` addressed to that teammate's name.

### 8. Review Plans and Monitor Progress (continuous loop)

Do NOT wait for all teammates to finish before reviewing. Process each teammate's output as soon as it arrives.

The wait between iterations of this loop is passive (C-19). When no teammate has produced new output, control returns to the runtime rather than being held by a scheduled future prompt. Do not schedule a wake-up, a cron job, or any other future prompt whose body names this command — such a prompt, when it fires, re-enters Step 1 against the same input and produces a second team the fellow never approved.

Repeat the following loop until all teammates have completed implementation:

1. Check teammate progress from what arrives: teammates report plans and commits through `SendMessage`, and when a teammate's turn ends an idle notification arrives carrying its final answer. Both arrive automatically; the fellow does not poll for them
2. Before acting on any arrival, read the teammate's row in the ledger (C-22). One completion can arrive twice, as the teammate's report and again as its idle notification; if the row already records the event, drop the arrival as a duplicate. Whenever the fellow does act — approving, rejecting, accepting a commit — it updates the row in the same turn, so the record stays ahead of the next arrival
3. For each teammate that has reported a plan but not yet been reviewed:
   - Evaluate using the `team-fix-strategy` skill's plan evaluation criteria
   - Does the plan address the root cause — why the problem exists? (C-7)
   - If not, reject and name what the root cause actually is and what direction to pursue (C-8)
   - If yes, approve and tell the teammate to proceed. Remind them to commit after each fix
4. For each teammate that has just reported a commit, require the commit hash in the report (C-17) and immediately run `git show --stat <hash>` to confirm only files within that teammate's assigned scope appear. If foreign files have been swept in, halt that teammate and any teammate whose work was scooped up, and treat it as an incident under the procedure in step 8.5 (C-14)
5. For teammates already implementing, monitor for completion or issues
6. If a teammate encounters an unexpected issue: help them understand (you may read code for analysis), guide toward a solution, but do NOT write the fix yourself (C-1)

Deliverable: for each plan, the decision — approval with a go-ahead, or rejection with the root cause and the direction to pursue (C-8). The decision is what the teammate and the user act on; the criteria the fellow checked to reach it are the reasoning behind the decision (C-21).

### 8.5 If a staging incident occurs

A staging incident means a commit contains files outside its author's assigned scope, or a teammate's unstaged work was swept into another teammate's commit. Recovery rewrites history, so it must not race a teammate that is still working, and a message cannot guarantee that (C-16). The procedure below applies to incidents detected during the monitoring loop in step 8; the same procedure is used for incidents detected during verification in step 9.

1. Stop every teammate that could still write to the index with TaskStop, by name — not only the ones involved. Unlike a message, a stop is an interrupt: the teammate's turn ends, the command it was running is killed, and it leaves the team's `members`.
2. With all of them stopped, read `git status` and `git log`. Nothing can move underneath the recovery now. A stop can land mid-edit; a half-finished change in the working tree belongs to the teammate the ledger assigns that file to, and stays where it is.
3. Choose the recovery method by what the history allows. If no commits have been built on top of the bad one, prefer `git reset --soft HEAD^` and re-commit with correct staging. If subsequent commits exist that cannot be cleanly recreated, reword the bad commit so that its message matches the actual contents. No file changes, so there is no merge-conflict risk. The Bash tool has no interactive editor, so write the new message to `<git dir>/reword-msg`, where `<git dir>` is the absolute path `git rev-parse --absolute-git-dir` prints, and hand git both of its editors as commands; `--autostash` carries the teammates' uncommitted edits across:

   ```bash
   GIT_SEQUENCE_EDITOR="perl -pi -e 's/^(pick|p) /reword / if \$. == 1'" \
   GIT_EDITOR="cp '<git dir>/reword-msg'" \
   git rebase -i --autostash <commit>^
   ```

   Then remove `reword-msg`. If the rebase stops, run `git rebase --abort` and take it to the user. When it succeeds, the bad commit and every commit after it have new hashes: read them from `git log` and correct the ledger rows that record the old ones.
4. After recovery, message each stopped teammate by name. The message brings the teammate back with its conversation intact. Tell it that it was stopped mid-work, what the new `HEAD` is, and to re-observe its position with `git log -1` and `git status` before resuming, per C-17. Record the incident and each restart in the ledger.

### 9. Verify Outcomes

After each teammate reports completion, verify by examining the actual output — not the teammate's description (C-9):

1. Read the git diff of the teammate's commits
2. Confirm the changes match the approved plan. If they deviate, treat the deviation as unapproved and require a revised plan (C-10)
3. Confirm each commit contains only files within the teammate's assigned scope (C-14)
4. Confirm each issue assigned to the teammate is actually resolved in the diff
5. If any verification fails, send the teammate back to revise before accepting

Deliverable: each teammate's pass or fail, and for a fail the reason it is being sent back to revise. The diff the fellow read and the items it matched are how it reached that verdict (C-9).

Do NOT proceed to the simplification pass until all teammates pass verification.

### 10. Stand Down the Teammates

Teams are stood down one teammate at a time; there is no single-operation team deletion. The boundary this step exists to draw — no teammate is active once the fellow starts writing to the index — is drawn by standing every teammate down explicitly.

Once every teammate has passed verification, send each teammate a `shutdown_request` through `SendMessage`, individually by name (C-16). A teammate approves with a `shutdown_response` and its process exits. Do not treat the request as the stand-down: a cooperative message is not an interrupt (C-16), so the teammate is down only once it has actually exited.

Confirm the whole team is down by reading the `members` array in `~/.claude/teams/session-{first segment of $CLAUDE_CODE_SESSION_ID}/config.json` — the same artifact the Step 5 precondition reads (C-20) — and seeing that only the lead remains; that artifact, not the arrival of `shutdown_response` messages, is the authoritative signal that teardown is complete (C-9). Do not end the turn to wait for those acknowledgements to arrive — the passive-wait discipline of Step 8 (C-19) governs waiting on teammate *work*, not this teardown, and treating it as a wait is what stalls the run. If a teammate still appears in `members`, read the file again a few seconds later, up to three readings in all. A teammate that rejects the request, or is still listed at the third reading, is stopped with TaskStop. The bound can be this short because every teammate has passed verification: its work is committed, so a stop interrupts nothing half-written, and an approved shutdown needs only a single turn to take effect. Once a teammate is down, send it nothing further: a message to a teammate that is not running brings it back. This reading is the fellow's own machinery.

Deliverable: the completed stand-down — the team is down, only the lead remains. The reading of `members` that established it is how the fellow confirmed the result it reports (C-21).

This stand-down is what reopens the fellow's permission to write code. The simplification pass that follows is the fellow's responsibility: the fellow is the one writing to the index when commits land, whether the pass itself is delegated to a skill or run inline. With no teammate active, there is no risk that a stray teammate writes to the index while the fellow is committing, and the C-1 relaxation applies only to the simplification pass, never to any phase in which teammates are still running (C-18).

### 11. Run the Simplification Pass

The simplification pass is delegated to Claude Code's built-in `/simplify`, invoked through the Skill tool with the skill name `simplify`. This is the cleanup-only review — it improves the quality of the changed code for reuse, simplification, efficiency, and altitude without hunting for correctness bugs (C-18). It is part of Claude Code itself, so there is no plugin to install and no availability check to perform; the requirement is only that Claude Code is recent enough to ship it (see the README).

The pass must review the commit range the team produced, not its default target of the working tree or the upstream diff. Pass the range `<starting-commit>..HEAD` — built from the starting commit recorded in step 6 — to the skill as its argument. If the skill does not accept the range through its argument, state in the invocation that the scope under review is exactly the diff `<starting-commit>..HEAD` so the range is unambiguous either way.

`/simplify` applies its fixes to the working tree. It must not commit them: committing is the fellow's responsibility under the path-limited rule in C-15. State this in the invocation.

The pass runs in this conversation: it launches its own review agents, waits for their completion notifications, and then applies fixes. When it has finished, the fellow lands the result:

- Read the working tree with `git status` and the diff. For each file the pass modified, commit it with `git commit -- <path>` and a message describing what was simplified and why, consistent with C-15. Earlier teammate commits are not amended; the simplification fixes land as new commits on top.
- If the pass committed on its own despite the instruction, do not amend. Confirm with `git log` and `git show --stat <hash>` that each new commit contains only files within the team's commit range and does not sweep in foreign files; if a commit violates C-15, treat it as a staging incident and recover under the step 8.5 procedure.
- If the pass reports no changes, no commit is added.

Report the pass result in step 12 so the user can see that it ran, whether it changed anything or found nothing.

### 12. Report Completion

Once the simplification pass has finished, summarize the results to the user:

- Total issues addressed
- For each file: what was changed and why
- List of commits made by teammates
- The simplification pass result: what it changed, or that it ran and found nothing
- Any issues that could not be resolved (with explanation)

Output this summary directly in the terminal (do not write to a file). Then remove the ledger by running `bash "${CLAUDE_PLUGIN_ROOT}/commands/clean-ledger.sh"`; its job ended with the run, and a ledger left behind is how the next run recognizes an unfinished one (C-20).
