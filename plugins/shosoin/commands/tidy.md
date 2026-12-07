---
description: Examine every document in the project — whether it sits on its proper shelf and whether what it says is still true, planted copies that differ from what shosoin ships included — report with evidence, and fix what the user approves.
argument-hint: "[整える対象のパス（省略時はカレントプロジェクト全体）]"
allowed-tools: Read, Glob, Grep, Bash, Write, Edit
---

# Shosoin Tidy

Examine the project's written knowledge, report, and fix what the owner approves. The examination is the same one `/shosoin:inspect` runs, so the two never disagree about what is wrong; tidy adds the plan and the fixing. The report never assumes its own approval.

## Step 1 — Examine

Run the examination in `${CLAUDE_PLUGIN_ROOT}/skills/shelving-contract/references/examination.md`, scoped to `$ARGUMENTS` if it names a path, and present its report.

## Step 2 — Plan

After the report, present the plan: the ordered list of what would bring the project into contract and back in line with reality.

- Moves, splits, extractions, and index updates for misplaced content. For each, name every link and index entry that must move with it.
- Mechanical fixes: dead links, renamed paths, index rows, supersede back-links, the ADR status migration to `Active` / `Inactive`, calque-to-ordinary word substitutions.
- Missing pieces: contract procedures and guarantees to install.
- The owner's questions from the report, each with the action its answer would lead to: a planted copy brought level with what shosoin ships or left as it is, a note promoted or deleted, a `Proposed` ADR marked `Active` or `Inactive`, an ambiguous destination chosen.
- Substantive staleness, as writing work with a proposed owner. It is never performed by tidy: closing a staleness finding by inventing content replaces stale truth with fresh fiction.

If the examination came back clean, say so plainly and stop.

## Step 3 — Fix, only on approval

Wait for the owner's explicit approval, in whole or by item, and for their answer to each question. Then execute what was approved as one coherent act: move files with `git mv` so history follows, perform splits and extractions, and update every cross-link and index table in the same pass. A move that leaves a dangling link is not done. Install procedures and guarantees exactly as `${CLAUDE_PLUGIN_ROOT}/skills/shelving-contract/references/templates.md` specifies, merging into any existing settings, never overwriting them. Bring a planted copy level as `content-inspection.md` describes.

Finish by running the examination again on the touched areas and summarizing what changed. Do not commit; the owner reviews the working tree.
