---
name: shelving-contract
description: This skill should be used when the user asks where a document or a piece of knowledge belongs in a repository, asks about the roles of CLAUDE.md vs README.md vs docs/ vs adr/ vs references/ vs notes/, asks whether something should be a project skill or a rule rather than a docs page, mentions "ドキュメントを整理したい", "この情報どこに書くべき", "作業メモはどこに置く", "docsとREADMEの役割", "これはスキルにすべき?", "手順はどこに書く", or when Claude is about to create or move a documentation file in a project that carries no `shelve-knowledge` skill of its own; where the project has that skill, the moment belongs to it and this skill answers questions about the contract itself. Provides the shelving contract that assigns every kind of written knowledge exactly one home.
allowed-tools: Read, Glob, Grep
---

# The Shelving Contract

A repository's written knowledge is split across six shelves plus one entrance. Each kind of content has exactly one home, and the same content is never written into more than one of them. This skill carries the contract; consult the reference that matches the task at hand rather than loading all of them.

- `references/contract.md` — the contract itself: what each shelf holds, why the split exists, how the shelves are read selectively, and the operational discipline that keeps it alive. Read before examining, reorganizing, or explaining the structure.
- `references/placement-guide.md` — the placement procedure: how to classify a given document or piece of content, the common misplacements and their fixes, and what must not be moved. Read when deciding where something belongs.
- `references/content-inspection.md` — the verification procedure: how to check a document's claims against the repository, per shelf, with the standard of evidence. Read when judging whether a document is still true rather than where it lives.
- `references/examination.md` — the one examination `/shosoin:inspect` and `/shosoin:tidy` both run: inventory, placement, mechanical checks, content, and the report. Read when running either command.
- `references/templates.md` — skeletons for every entry-point file the structure needs, and the guarantees setup installs. Read when creating missing pieces or bootstrapping a project.
- `references/default-constitution.md` — the constitution seed setup plants as a project's CLAUDE.md when the owner has none of their own. Read only when generating a CLAUDE.md.

The one rule that outranks all others: when knowledge is written onto two shelves, both copies become untrustworthy, because a reader can no longer tell which one moved with reality. Every placement decision serves that rule. Its sharpest corollary guards the constitution: CLAUDE.md is the hardest shelf to enter, and only knowledge every other shelf has refused may live there. Its everyday corollary guards `docs/`: what is carried out in steps is written as a project skill from the start, and a convention whose reader would not know to look for it is given a trigger that links to its page.

Three commands drive this skill's knowledge: `/shosoin:inspect` examines where each document lives and whether it is still true, and reports; `/shosoin:tidy` runs the same examination and fixes what the owner approves; `/shosoin:setup` bootstraps the structure in a project that has none. When the user asks placement questions in passing, answer from the references directly without invoking a command.
