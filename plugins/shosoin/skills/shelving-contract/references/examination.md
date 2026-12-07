# Examination

The one examination `/shosoin:inspect` and `/shosoin:tidy` both run. It looks at where each document lives and whether what it says is still true, and it ends in a report. The two commands differ only in what follows the report: inspect stops there, and tidy goes on to fix what the owner approves. Because they run the same examination, neither sees anything the other misses.

Read `contract.md` before starting, `placement-guide.md` before judging where content belongs, and `content-inspection.md` before checking what content says. Those are the rubrics; do not improvise others.

## Step 1 — Inventory

Collect the project's documents: every `*.md` outside dependency and build directories, plus data-shaped files that look like reference material. Include the project's own `.claude/skills/*/SKILL.md` and `.claude/rules/*.md`: their location belongs to the tool, their content to the project. Include the planted copies `content-inspection.md` names. Exclude what the placement guide marks as unmovable: tool-owned files, `LICENSE`, `CHANGELOG.md`, configs, the rest of `.claude/`, `.github/`. If the command was given a path, scope the inventory to it.

Before classifying anything under `docs/`, check whether the tree belongs to a static site generator — `mkdocs.yml`, `docusaurus.config.*`, `conf.py`, or `book.toml` beside it. A generator-owned tree keeps its internal layout: findings inside it are still reported, but as proposals the owner weighs, never as moves.

## Step 2 — Placement

For each document, apply the placement guide's classification questions, in its order — the constitution is asked last, as the gate hardest to enter. Read the file; classification by filename alone is guessing. For mixed files, classify per section and note which portions sit on the wrong shelf. Record, for every finding: the file, the misplaced content, which question it failed, and the proposed destination.

Then check the structural health of the shelves themselves:

- Do the entrances exist — root README's documentation map, `docs/README.md`, `adr/README.md`?
- Is `adr/` at the repository root? A `docs/adr/` is itself a finding.
- Does the same content appear on more than one shelf?
- Are there orphan documents no index or page links to?
- Does any `docs/` page, or section of one, consist of steps? Each is a procedure waiting on the wrong shelf.
- Does the project carry the contract's own three procedures, `shelve-knowledge`, `write-adr`, and `close-notes`, in `.claude/skills/`? A missing one is a finding, installed from `${CLAUDE_PLUGIN_ROOT}/assets/skills/` as the templates reference describes.
- Does any skill restate a convention or a decision instead of linking to it?
- Does any trigger in `.claude/rules/` restate its page, and do any two triggers name the same moment?
- Is there a convention page that bites only under certain paths or in one kind of work, with no trigger? Put the placement guide's trigger question to it.
- Does `notes/` hold durable knowledge?
- Does the project carry the guarantees — `autoMemoryEnabled: false`, the `attribution` block, and the three shosoin hooks in `.claude/settings.json`, with their scripts present in `.claude/hooks/`? A missing or half-installed guarantee is a finding.

## Step 3 — Mechanical checks

Run the mechanical checks from `content-inspection.md` across the whole scope. Where the documentation language is not English, run its language check in the same pass. These are cheap, objective, and often explain the deeper findings.

## Step 4 — Content

Apply the per-shelf checks from `content-inspection.md`. Read each document, extract its checkable claims, and verify them against the repository. Give each document a verdict: current, stale with the contradicted claims listed, or unverifiable with the reason. For ADRs, check immutability through git history. For `notes/`, judge whether each note's task is visibly closed. Compare each planted copy with the file shosoin ships — the one under `${CLAUDE_PLUGIN_ROOT}`, the version installed now.

## Step 5 — Report

Present, in this order:

1. A one-screen map of the current structure, each document with its shelf.
2. The findings, most damaging first: documents whose staleness would actively mislead a reader today, structure the contract requires that is missing, documents on the wrong shelf, broken mechanics, then unverifiable claims worth a note. Every finding carries its evidence — a misplacement names the question it failed, a staleness finding pairs the claim with the disk reality.
3. The questions only the owner can answer: planted copies that differ from what shosoin ships, notes whose task has closed, `Proposed` ADRs, destinations that are genuinely ambiguous.
4. The overall verdict. A clean result is stated plainly; it is a result, not a disappointment, and no problem is invented to show work.
