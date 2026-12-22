---
description: Conjure one autonomous routine — a shikigami — through a short dialogue: pick its duty, its schedule, confirm its safety fences, and register it with the machine's scheduler.
argument-hint: "[務めの一言（省略可。夜間巡回・週次収穫・朝の定点報告など）]"
allowed-tools: Read, Glob, Grep, Bash, Write, Edit, ToolSearch, CronCreate, CronList
---

# Summon a Shikigami

Conjure exactly one shikigami — a scheduled, autonomous routine that runs when the user is away and reports back every time. This command shapes one familiar through dialogue, confirms it will do nothing irreversible, and binds it to a scheduler on this machine. Summon one at a time; a batch of familiars conjured without deliberation is a batch the user cannot reason about.

Read `${CLAUDE_PLUGIN_ROOT}/skills/shikigami-craft/references/discipline.md` before conjuring anything — it is the code every shikigami is bound by, and the fences in step 3 come from it. Read `${CLAUDE_PLUGIN_ROOT}/skills/shikigami-craft/references/routines.md` for the duty templates offered in step 1.

## Step 1 — Choose the duty

Offer the user the templates from `routines.md` — the nightly sweep of every repository, the weekly retrospective harvest, the morning fixed-point report, the watch kept on a URL or a repository — or let them describe a duty of their own. Whichever they pick, write the duty down as a concrete, self-contained instruction: what the shikigami looks at, what it does with what it finds, and where the boundary of that work lies. A duty stated vaguely becomes a shikigami that wanders.

Every duty carries a token budget. Name it here — an upper bound on how much work one firing may spend — so a single run cannot expand without limit. The budget is part of the duty, not an afterthought.

## Step 2 — Set the schedule

Decide how often the shikigami wakes and at what local time. Translate it into a standard five-field cron expression. When the user's timing is approximate, nudge the minute off the :00 and :30 marks so many familiars across many machines do not all wake at the same instant.

## Step 3 — Confirm the fences

Walk the user through the code in `discipline.md` and confirm this shikigami honors it, in plain language:

- It takes no irreversible action. What it finds, it reports as a proposal; execution waits for the user's approval on their next visit.
- It stays inside its duty and its token budget.
- It writes a report every single time it runs, because a familiar whose work is never seen is no familiar at all.
- It can be dismissed at any moment with `/shikigami:dismiss`.
- If it has nothing new to say run after run, it proposes its own dismissal rather than repeating itself into wallpaper.

Do not proceed to registration until the user confirms the fences hold. This confirmation is the gate: it is where the user, not the tool, decides that this autonomous routine is safe to let loose.

## Step 4 — Find the scheduler

A shikigami is not magic; it is a scheduled job. Its two promises, to work while no session is open and to leave its report on this machine, decide which scheduler can carry it:

| Scheduler | Runs with no session open | Reaches `~/.claude/` | Use |
|---|---|---|---|
| A local scheduled task of the Claude desktop app | Yes, while the app is open and the computer is awake | Yes | The first choice |
| A system scheduler (crontab, launchd) running `claude -p` | Yes, while the computer is awake | Yes | When there is no desktop app |
| `CronCreate` | No. It fires only inside this session, and a recurring job expires 30 days after it is created | Yes | Only if the user wants a familiar for this session and says so |
| `/schedule` | Yes, in the cloud on a fresh clone | No | Never: neither the register nor the report file exists there |

Write the prompt the woken session will receive first, because every scheduler needs it. That session starts without this conversation, so the prompt carries the whole duty from step 1, the token budget, the report file's absolute path with the instruction to append a dated entry on every run, and the fences of step 3 written out in full. Add that a run can start late: after sleep, the desktop app makes up one missed run, so a duty that depends on the hour checks the clock first.

Then register it:

- **Desktop app.** Search with `ToolSearch` for `scheduled task`. A local session of the desktop app has tools that create, list and update local scheduled tasks; use the one that creates, with the cron expression from step 2, and keep the task's name as the handle. Tell the user to click **Run now** once on the task's page and allow the permissions the duty needs, because a run that stops at a permission prompt waits there unseen.
- **No such tool, as in a terminal session.** This command cannot reach the scheduler, so do not pretend otherwise. Record the shikigami as **dormant** and hand over what the user needs to register it: the prompt and the schedule, to be entered in the desktop app under **Code > Scheduled > New task** with **Only on this computer** turned on, or as a crontab line. A `claude -p` run cannot answer a permission prompt, so the crontab line names the tools the duty needs with `--allowedTools`, writing to the report file included; ask the user to run it once by hand and check that the report appears. Do not edit the user's crontab yourself. Ask the user to say when it is registered, and then replace `dormant` in the register with where it was registered.
- **`CronCreate`, on the user's explicit choice.** Say before registering that the familiar stops when this session ends and returns only if the session is resumed, and that it expires after 30 days.

A dormant shikigami honestly labeled is worth more than a running one falsely claimed. Record in the register which scheduler holds it and how long that lasts, so `/shikigami:muster` can repeat it.

## Step 5 — Enter it in the register

Append the shikigami to `~/.claude/shikigami/register.md` (create the file and its parent directory if absent). Record its name, its duty, its schedule, its token budget, its report destination, the scheduler and the handle in it (or `dormant` with the hand-off prompt and schedule), and what is known about the scheduler's persistence; for `CronCreate`, that is this session's id (`echo $CLAUDE_CODE_SESSION_ID`) and the date the job was created. The register is the shared memory of which familiars exist; a shikigami that runs but is not written here cannot be mustered or dismissed.

Each shikigami reports to `~/.claude/shikigami/reports/<name>.md`, appending a dated entry every run. Create the reports directory now so the first firing has somewhere to write.

## Step 6 — Hand over

Tell the user what was conjured: the shikigami's name, its duty, when it will next wake, where it will report, and — stated plainly — whether it is truly scheduled or dormant awaiting their hand-off. Do not commit anything; the user reviews their own machine.
