# Content Inspection

How to verify that a document's content still tells the truth. Placement says where a book lives; inspection says whether the book can be trusted. The contract's ground for this is the principle that records describe a moment: every page was true when written, and the code has moved since.

## The standard of evidence

A staleness finding pairs the document's claim with the reality on disk: "the page says X, the repository shows Y", with both sides quoted or precisely located. A claim that cannot be checked against anything is reported as unverifiable, which is a verdict in its own right, not a failure of the inspection. Never report a claim as stale on suspicion alone.

## Mechanical checks, run on everything first

- Every relative link resolves to an existing file and anchor.
- Every index table row points to a file that exists, and every file in the directory appears in its index.
- Code fences naming commands, scripts, or make targets correspond to things that exist in the repository's manifests.
- Every skill in `.claude/skills/` appears in the procedures table of `docs/README.md` unless it is a trigger, and every row of that table points to a skill that exists.
- Every file in `.claude/rules/` has `paths`, every pattern in it matches at least one file on disk, and the page each trigger links to exists. A pattern that matches nothing is a trigger that can no longer fire.
- No link from `docs/`, `adr/`, a skill, CLAUDE.md, or the README points into `notes/` — a durable shelf depending on a disposable one is a dead link that has not happened yet.
- Where the project carries the guarantees, `autoMemoryEnabled: false`, the `attribution` block, and the shosoin hooks in `.claude/settings.json`, the hook entries still point at scripts that exist and are executable. A guarantee whose script has gone missing protects nothing while looking installed.

## Per-shelf checks

### docs/ — does the description match the disk?

Extract the checkable claims: file paths, directory layouts, function and class names, config keys, column definitions, command invocations, environment variables. Verify each against the repository. A `docs/` page earns one of three verdicts: current (claims verified), stale (specific claims contradicted, listed), or unverifiable (describes systems the inspection cannot reach — say which).

### .claude/skills/ — can the steps still be carried out?

Extract what each step names — commands, scripts, paths, file names, other skills — and verify each against the repository, exactly as for a `docs/` page, with the same three verdicts. A procedure is the most dangerous document to leave stale, because it is followed rather than read: a wrong path in a description is noticed, a wrong command in a step is run. Check also that a skill with steps that publish, send, or otherwise reach outside the working tree, or that delete what git cannot restore without the owner approving the list first, carries `disable-model-invocation: true`.

### adr/ — is the record still a record?

- Every record carries the expected sections: context, decision, consequences, and the alternatives that were considered. An ADR without alternatives is a memo wearing a uniform.
- Status values come from the project's declared vocabulary, supersede chains link both ways, and no record is marked superseded by a record that does not exist.
- The status vocabulary is the current one: `Active` and `Inactive`. A collection still on the older four values is a finding, offered as a migration with the mechanical fixes: `Accepted` becomes `Active`; `Superseded by ADR-XXXX` becomes `Inactive` with a `Superseded by ADR-XXXX` line, and the successor gains the matching `Supersedes` line; `Deprecated` becomes `Inactive`. A `Proposed` record is the one value with no mechanical answer — whether the decision was taken is the owner's to say — so each is listed for the owner to mark `Active` or `Inactive`. The migration rewrites the status section of `adr/README.md`, the `Status` line in `adr/template.md`, every record's status line, and the index rows in the same act; it touches only status lines and supersede links, which immutability permits.
- Records have not been rewritten after they were written. Check with `git log --follow` on each record: substantive edits after its date violate immutability. Status-line updates and link fixes are legitimate; changed reasoning is not.
- Consequences that name `docs/` pages point at pages that still exist.

### CLAUDE.md — are the values still values?

- Each section states a value general enough to guide unanticipated situations. A section that has decayed into a list of specific cases is drift, and the contract's own test applies: could several distinct rules still be derived from it?
- Principles do not contradict each other, and none is contradicted by what the repository observably does. A value the codebase systematically violates is either a dead letter or a finding about the code — report it, do not judge which.

### Planted copies — do they still match what shosoin ships?

Setup plants copies of files this plugin ships, and the plugin moves on after they are planted. Compare each copy the project carries with the shipped file it came from:

- The constitution body in CLAUDE.md against the body of `${CLAUDE_PLUGIN_ROOT}/skills/shelving-contract/references/default-constitution.md`, below its divider. A CLAUDE.md that carries no constitution body, because the owner keeps theirs in user scope, has nothing to compare; the project's own values appended after the body are not part of the comparison.
- The orientation block and the shelving-contract section in CLAUDE.md against the ones in `templates.md`.
- `shelve-knowledge`, `write-adr`, and `close-notes` in `.claude/skills/` against `${CLAUDE_PLUGIN_ROOT}/assets/skills/`. These were rendered into the project's language and phrasing when planted, so compare what they say and the steps they carry, not their wording.
- The three hook scripts in `.claude/hooks/` against `${CLAUDE_PLUGIN_ROOT}/assets/hooks/`, byte for byte.

A difference is reported as a question, not as staleness: name the copy, show the difference, and ask the owner whether it is intended. The planted copy is the owner's to amend, so the inspection does not guess whether the difference is the plugin moving on or the owner editing; the owner answers that in one look. When the owner asks for it, the copy is brought level with the shipped file — rendered again for a skill — and the owner's appended values and paths changed to fit the disk are kept.

### references/ — has the snapshot drifted?

`references/` cannot be verified against the live system it snapshots — that is its documented weakness. What can be checked: whether the code's expectations still match the snapshot's shape. Column counts, field names, and index constants that appear in both code and reference data should agree. Where the code has moved past the snapshot, the snapshot is stale by proxy, and that is reportable evidence.

### notes/ — is anything still alive in the morgue?

A note is trustworthy only while its task is. For each file, judge from the repository whether the task it served is visibly closed — the PR merged, the feature landed, the handover superseded by later work. A note whose task is closed and that was neither promoted nor deleted is a finding: its contents are outside trust, and anything durable inside it is knowledge parked where it is destined to be deleted. Report it as a promote-or-delete decision for the user; inspection does not judge which parts deserve promotion.

### README — is the front door honest?

Quickstart commands exist and match the manifests. The documentation map's links resolve. The project description does not promise features the repository visibly lacks.

## The language check, on project-language documents

Where the documentation language is not English, check each document's vocabulary against the contract's language rule: terms of art in their original form or that language's usual transliteration, process words as everyday words. A term of art translated into a literary calque is a finding, because later documents copy the collection's existing records as house style and the drift compounds with each one written. Report the word, where it appears, and the ordinary form; the fix is a word substitution and rides with the mechanical fixes. Flag only vocabulary the project's own readers would not use — never sentence style, and never the project's genuine domain terms.

## What inspection does not judge

Whether the prose is well written, whether the design described is good, and whether a decision was wise. Inspection verifies correspondence with reality, not quality of thought. A wrong-headed ADR that accurately records its wrong-headed reasoning is a healthy record. The language check above is the one vocabulary-shaped exception, and it reaches only translated terms of art, not writing.

## Fixing

Inspection reports; `/shosoin:tidy` fixes. Mechanical staleness — a renamed file, a moved path, a dead link, an index row — is offered as a fix the user can approve, executed with the same one-act discipline as any structure change. Substantive staleness — a page describing an architecture that no longer exists — is reported as writing work with a proposed owner, because rewriting knowledge requires knowledge, and inventing it to close a finding would replace stale truth with fresh fiction.
