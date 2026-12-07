---
description: Examine every document in the project — whether it sits on its proper shelf and whether what it says is still true, planted copies that differ from what shosoin ships included — and report, changing nothing.
argument-hint: "[点検対象のパス（省略時はカレントプロジェクト全体）]"
allowed-tools: Read, Glob, Grep, Bash
---

# Shosoin Inspect

Examine the project's written knowledge and report. Inspect changes nothing: it is the examination alone, so it can be run at any time without the owner having to weigh a plan. `/shosoin:tidy` runs the same examination and then fixes what the owner approves.

Run the examination in `${CLAUDE_PLUGIN_ROOT}/skills/shelving-contract/references/examination.md`, scoped to `$ARGUMENTS` if it names a path, and present its report. Close by saying that `/shosoin:tidy` fixes what the report found, after the owner approves each item.
