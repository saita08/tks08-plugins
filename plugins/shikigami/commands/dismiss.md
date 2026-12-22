---
description: Dismiss a shikigami — remove its schedule from the scheduler and strike it from the register, so a familiar that is no longer wanted stops running.
argument-hint: "<解任する式神の名>"
allowed-tools: Read, Glob, Grep, Bash, Edit, ToolSearch, CronDelete, CronList
---

# Dismiss a Shikigami

Release a familiar from duty. Dismissal must be complete: a shikigami struck from the register but still firing on the scheduler is a ghost that works unseen, and one removed from the scheduler but left in the register misleads every future muster. Both halves move together, or the dismissal is not done.

## Step 1 — Find the shikigami

Read `~/.claude/shikigami/register.md` and locate the shikigami named in `$ARGUMENTS`. If no name was given, list the familiars on the register and ask which one to dismiss — do not guess. If the named shikigami is not on the register, say so and stop; there is nothing to dismiss.

## Step 2 — Remove its schedule

Read the shikigami's scheduler handle from its register entry.

- If a local scheduled task of the desktop app holds it, find the app's tools with `ToolSearch` (query `scheduled task`), and delete the task, or pause it when there is no tool that deletes. When the tools are not here, as in a terminal session, ask the user to delete it on the app's **Scheduled** page, and leave the register alone until they say it is gone. Deleting a task leaves its folder in `~/.claude/scheduled-tasks/`; mention it rather than removing it.
- If `CronCreate` holds it, cancel it with `CronDelete` by its job id. When `CronList` does not show the job, it belonged to another session: it fires only while that session is open, so it can only be dismissed there. Strike the entry here once that session is closed for good or 30 days have passed since the job was created; otherwise keep it and tell the user which session to use.
- If its entry names anything else, such as a cloud routine made with `/schedule` by an earlier version of this plugin or a crontab line the user added, find a tool that deletes it with `ToolSearch`, or tell the user where to remove it themselves. Keep the register entry until it is gone.
- Confirm the removal succeeded before going on.
- If the shikigami is recorded as **dormant** (it was never registered with a reachable scheduler, only handed off for manual registration), ask whether the user registered it by hand since. If they did, treat it as held by that scheduler and follow the matching case above. If they did not, there is nothing to cancel.

## Step 3 — Strike it from the register

Remove the shikigami's entry from `~/.claude/shikigami/register.md`. Leave its report file at `~/.claude/shikigami/reports/<name>.md` in place; it is the record of what the familiar did while it served, and a dismissal is not a reason to erase history. Tell the user the report remains and where it is, in case they want to keep or clear it themselves.

## Step 4 — Confirm

Tell the user the shikigami is dismissed: its schedule cancelled (or, if dormant, that there was none to cancel and what they must do by hand), and its entry struck from the register. Do not commit anything; the user reviews their own machine.
