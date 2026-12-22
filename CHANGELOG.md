# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.4.27] - 2026-12-22

### Removed
- broad-review: **Breaking** — the plugin is removed from the marketplace. Claude Code's own `/code-review` now does this job: put your coding standards in a `REVIEW.md` at the root of your repository, and it follows them from Claude Code 2.1.333 on. The eleven criteria the plugin carried live on in the `REVIEW.md` that 4ldk ships, and `/parallel-fix` with no arguments writes the findings to a file in `notes/` before it fixes and commits them. For a report alone, ask for the file in the same message as `/code-review`. The per-file comment drafts are gone; `/code-review --comment` posts comments on the pull request instead

### Changed
- 4ldk: `/4ldk:scaffold` also writes a `REVIEW.md`, so `/code-review` checks every change against the architecture's rules and a set of code criteria; an existing `REVIEW.md` keeps its text and gains only the sections it lacks. It takes effect once merged to the default branch
- 4ldk: `/4ldk:check` also reports where the project's `REVIEW.md` has fallen behind the shipped rules
- parallel-fix: `/parallel-fix` with no arguments no longer asks you to paste the feedback — it takes the findings of the latest `/code-review` in the conversation, or runs one, and writes them to `notes/code-review-<branch>.md` before fixing
- shikigami: `/shikigami:summon` registers a familiar as a local scheduled task of the Claude desktop app, which keeps running after the session closes and can write its report on your machine; from a terminal it hands you the prompt and schedule to register. It no longer uses `/schedule`, whose cloud runs cannot reach the reports, and uses `CronCreate` only if you accept that the familiar ends with the session
- mission-control: the Slack notice now arrives after every response instead of only the first one in a session

### Fixed
- mission-control: the guidance for a scheduled morning briefing points to the desktop app's local scheduled tasks or a system cron; `/schedule` runs in the cloud, where your settings file and `gh` login do not exist
- goal-architect: `/goal` advice reflects current behavior — a goal can also end as impossible, and evaluation waits while background work is running
- parallel-fix: when a commit has swept in another teammate's files and later commits sit on top of it, the recovery now runs without an interactive editor, which Claude Code does not have
- parallel-fix: before starting, it asks about uncommitted changes in the files it will fix, which could end up in a teammate's commit
- parallel-fix: calling it again with no arguments resumes an interrupted run instead of starting a new review
- parallel-fix: teammates no longer edit a file assigned to someone else, which could put one teammate's changes into another's commit
- parallel-universe: the synthesis now reads the attempts themselves instead of only their scores, a failed attempt no longer renames the others, and the task and count reach the script
- grimoire: the bundled spells receive their target and return their results, so `/grimoire:cast` can report them; `great-migration` verifies the converted file in its worktree instead of the untouched original, and names targets whose agent failed; `exhaustive-audit` says when its reviewers failed instead of reporting a clean target
- dogfood-lab: `/dogfood-lab:report` counts plugin skills that were used, which it could list as never fired, shows uses under a short name separately, and lists each component once when several versions of a plugin are cached
- constitution-gardener: a session that could not be read is reported and retried by the next `/constitution-gardener:harvest`, a few times at most, instead of counting as free of friction
- constitution-gardener: the session limit you pass to `/constitution-gardener:harvest` takes effect
- idea-forge: a session that could not be read is reported and tried again by the next `/idea-forge:dig`, a few times at most, instead of counting as read
- constitution-gardener, idea-forge: long sessions no longer fail because of the operating system's limit on argument length
- idea-forge: the session limit you pass to `/idea-forge:dig` takes effect
- shosoin: `/shosoin:inspect` and `/shosoin:tidy` no longer have grounds to flag the `close-notes` skill that setup installs — only a procedure that cannot be taken back has to wait for a person to call it; `close-notes` now marks the notes git does not track before you approve their deletion
- shosoin: the contract no longer says in one place that procedures live in `docs/`; they live in `.claude/skills/`
- adventurer: the top rank covers all 22 achievements; it stopped at 20

## [1.4.26] - 2026-12-10

### Fixed
- shosoin: the CLAUDE.md that `/shosoin:setup` writes no longer tells Claude to read `adr/` before every change; it starts from `docs/README.md` and opens `adr/` only when a question of why arises, as the contract already said. In a project set up earlier, `/shosoin:inspect` and `/shosoin:tidy` show the old sentence as a difference from what shosoin ships and ask whether to replace it

## [1.4.25] - 2026-12-07

### Changed
- shosoin: **Breaking** — `/shosoin:audit` is renamed `/shosoin:tidy`. `/shosoin:inspect` and `/shosoin:tidy` now run the same examination — whether each document sits on its proper shelf and whether what it says is still true — so neither misses what the other would catch. `/shosoin:inspect` only reports and changes nothing; `/shosoin:tidy` reports and fixes what you approve, including the fixes `/shosoin:inspect` used to offer
- shosoin: the examination compares what setup planted — the constitution body, orientation block and contract section in CLAUDE.md, the three contract skills, the three hook scripts — with what the plugin ships now, and asks you whether each difference is intended; a replaced constitution seed no longer goes unnoticed

## [1.4.24] - 2026-12-05

### Changed
- shosoin: the bundled constitution seed is replaced by its 2026-12-05 revision — seven values instead of five, with a new one on calling a field's things by the field's own names, and the agent it addresses is now called the AI; the stray sentence about emoji is gone from the body, as the seed's preamble already said it was

## [1.4.23] - 2026-11-16

### Changed
- shosoin: ADR status is now just `Active` or `Inactive` — a new record is written as `Active`, so you are no longer asked to confirm a `Proposed` one; a replaced record becomes `Inactive` and links its successor. `/shosoin:inspect` offers to move an existing `adr/` to the two values and changes nothing until you approve; each `Proposed` record is put to you to mark `Active` or `Inactive`

## [1.4.22] - 2026-10-17

### Added
- kagiban: new plugin — principles Claude applies when you design encryption for the data an app stores: which fields to encrypt, how to keep and rotate the keys, and what an external API keeps of what you send it

## [1.4.21] - 2026-10-07

### Removed
- my-favorite-mcp: **Breaking** — the plugin is removed from the marketplace. If you had it enabled, the serena and context7 MCP servers it bundled stop loading; to keep them, add them to your own MCP configuration (`claude mcp add`, or a `.mcp.json` in your project)

## [1.4.20] - 2026-10-06

### Added
- risk-reward-lab: new plugin — how to design a game's play as a choice between risk and return so that no single move wins, and `balance-by-simulation`, which plays the game's logic thousands of times without a screen and sets the tables before and after a change side by side before any number is decided
- one-for-all-screens: new plugin — one screen for every device, and every device checking the one screen: a foundation that lays a browser game's screen out at one reference size and scales the whole of it into any frame, re-measuring safe-area insets an app's web view reports late, and a check that opens the game at real device sizes and names every element that moves and every line of text that leaves its box
- pixel-fixer: new plugin — turns image-generator "pixel art" into real pixel art at the game's own dot size: it finds the generator's grid, reads one colour per dot onto a shared palette, clears stray dots and doubled outlines, and writes a page that sets every frame beside its original with the overlap and colour difference measured

### Changed
- adventurer: **Breaking** — the plugin `claude-rpg` is renamed to `adventurer`, because plugin names starting with `claude-` are now reserved and the old name made the whole marketplace fail validation; `/claude-rpg:status` becomes `/adventurer:status`. Your enabled-plugin setting carries over on the next start, and unlocked achievements stay where they are in `~/.claude/claude-rpg/achievements.json`
- parallel-fix: `/parallel-fix` runs on current models again — it no longer depends on the task-list tools Claude Code leaves out on newer models, and instead tracks each teammate's progress in a ledger at `.claude/parallel-fix.local.md` in your project, removed by a bundled cleanup script after the final report; a ledger left by an interrupted run is offered for resuming the next time you invoke the command
- parallel-fix: when a commit sweeps in another teammate's files, the affected teammates are now stopped outright before history is repaired, instead of being asked to stop and acknowledge; requires Claude Code 2.1.198 or later
- broad-review: the README no longer asks you to set `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` — Claude Code 2.1.219 and later allow the review's fan-out by default, so the setting matters only if you have lowered the limit to `1` yourself
- broad-review: `/broad-review` follows how current Claude Code runs subagents — the review is launched in the background and the command waits for its completion notice instead of expecting a blocking call; if you interrupt the wait, the review agent is stopped and you are pointed at `/tasks` for anything still running; a small record of the running review is kept in `notes/pr{N}-review-delegation.md` so that calling the command again mid-review does not start a second one; requires Claude Code 2.1.232 or later
- easter-egg: `/easter-egg` proposes two to four candidates instead of always at least three

### Fixed
- grimoire, parallel-universe: `/grimoire:cast` and `/parallel-universe` hand the script to the Workflow tool inline, the way the current tool expects, instead of writing a temp file first

### Security
- constitution-gardener, idea-forge: the background sessions that read your transcripts now run with no tools and no MCP servers at all, so nothing written in a transcript can make them act; the previous deny-list left MCP tools and the subagent tool reachable

## [1.4.19] - 2026-09-21

### Added
- 4ldk: new plugin — a standard architecture for solo-developed products that Claude follows when laying out a project or placing code, with `/4ldk:scaffold` to build the skeleton and `/4ldk:check` to report violations without fixing them
- shosoin: a sixth shelf, the project's own `.claude/skills/`, for procedures — anything carried out in steps is written as a project skill from the start instead of a docs/ page, so it arrives when its moment comes; `/shosoin:audit` reports step-by-step docs/ pages as procedures on the wrong shelf, `/shosoin:inspect` checks that each skill's steps still name commands and paths that exist, and `/shosoin:setup` plants the contract's own three — `shelve-knowledge`, `write-adr`, `close-notes` — indexed from `docs/README.md`, so deciding where knowledge goes, recording a decision, and closing a task's notes keep working for every contributor even without the plugin; `/shosoin:audit` offers them to existing projects that lack them
- shosoin: triggers for docs/ pages that must not wait to be fetched — when a convention lands in docs/, the placement questions now ask whether its reader would know to look, and if not propose a `paths`-scoped rule in `.claude/rules/` or a pointer skill that carries only the condition and a link, never a copy of the page

## [1.4.18] - 2026-09-03

### Changed
- README: the repository is now a mirror synced from a private workspace; the Contributing section explains that pull requests opened here are reapplied in the workspace and ship with the next release, with a reply on the PR pointing at that release

## [1.4.17] - 2026-09-02

### Added
- shosoin: a language check — in projects documented in a language other than English, `/shosoin:inspect` flags terms of art translated into literary calques, with the ordinary form proposed as a fix, and `/shosoin:setup` proofreads the documents it writes against the same rule before handing over, because the first records planted become the style examples every later document copies
- shosoin: `/shosoin:setup` now verifies its own build before handing over — the inspection's mechanical checks run on the structure it just created, so links resolve, indexes match the disk, and hook scripts are executable on day one

### Changed
- ai-company-studio, baton, broad-review, claude-rpg, easter-egg, embassy, goal-architect, grimoire, handoff-bottle, lexicon, mission-control, new-toys, parallel-fix, sensei-notebook, shikigami, sketch-first, tengan, tsushinbo, veto-ledger: everything these plugins write in a language other than English — handoffs, ledgers, reports, briefings, commit messages, grader prompts — now keeps terms of art in their original form or that language's usual transliteration and uses everyday process words. Each plugin carries the rule in the one file its own writing path actually reads
- adr-keeper, constitution-gardener: ADRs and principle proposals written in a language other than English now keep terms of art in their original form or that language's usual transliteration and use everyday process words — and the prompts no longer speak of "ratification" or "decree", the words that came out as treaty language the moment a record was written
- shosoin: everything the plugin writes or says in the project's language now keeps terms of art in their original form or that language's usual transliteration and uses everyday process words

## [1.4.16] - 2026-08-23

### Added
- shosoin: two more guarantees installed beside the private-memory shut-off — an `attribution` setting that stops Claude Code from appending co-author trailers and generated-with lines, and a hook that refuses any write carrying an emoji, Bash included. `/shosoin:setup` installs all three, `/shosoin:audit` reports a missing one as a finding, and `/shosoin:inspect` checks their scripts still exist

### Changed
- shosoin: the bundled constitution seed is replaced by its 2026-08-23 revision — five values each carried with its reasoning, with no rules and no hard-constraints section, because what a setting or a hook guarantees is no longer asked for in the text

## [1.4.15] - 2026-08-19

### Added
- makuai: new plugin — a knowledge skill Claude loads when designing a free app's ad model, carrying product-agnostic principles for when ads may appear (audience-avoidance, whitelisted break points, two-stage gating), how often (auto-capping vs. reward-driven quiet periods), how they present (a pre-ad notice named in the product's own vocabulary, App Store Guideline 2.5.18, ATT timing), and how to build them (SDK seam, production values last, deterministic tests via injected randomness, time, and scene transitions)

## [1.4.14] - 2026-08-13

### Added
- shosoin: a fifth shelf, `notes/`, for task-lifetime work products — audit flags durable knowledge parked there and links pointing into it, and inspect reports notes that outlived their task as promote-or-delete decisions
- shosoin: Claude's private auto-memory is now shut off per project — the official setting, a hook that blocks memory access from Write/Edit and Bash alike, and a session-start cleanup that deletes memory already written. `/shosoin:setup` installs it in new projects, `/shosoin:audit` offers it to existing ones that lack it, and the pieces live in the project's own `.claude/` so they keep working even with the plugin disabled
- shosoin: `/shosoin:setup` seeds a project's CLAUDE.md from a bundled default constitution instead of an empty skeleton, and asks whether the project is personal or shared to decide how much of the seed to plant

### Changed
- shosoin: the constitution is now the hardest shelf to enter — classification asks every other shelf first, and a value-vs-rule touchstone sends mechanically checkable rules to docs/ conventions instead of CLAUDE.md
- shosoin: generated CLAUDE.md files are always written in English; other generated files keep the project's documentation language
- shosoin: the plugin now speaks of shelves instead of tracks — in its reports, in its README, and in the skill's name, renamed `four-track-contract` → `shelving-contract`

## [1.4.13] - 2026-07-22

### Fixed
- broad-review: README now documents the environment setting required for Claude Code 2.1.217+ so review fan-out keeps working
- broad-review: the review now stops with a clear message instead of silently degrading when that setting is missing

## [1.4.12] - 2026-07-18

### Fixed
- kurofune: stopping a dispatch now stops Grok itself — cancelling with Esc, quitting Claude Code, and shutdown signals all terminate the running grok process instead of leaving it working unsupervised in the background
- pluginize: the detection judge can no longer act on what it observes — its session now runs with no tools and no MCP servers, and its prompt marks the transcript as untrusted data, after a judge was caught replaying an instruction (an image-generation dispatch) it had merely watched

## [1.4.11] - 2026-07-18

### Changed
- kurofune: dispatch and result packaging now run on Node alone — python3 is no longer required, and `doctor` stops checking for it
- kurofune: the `kurofune-craft` skill no longer appears in the slash menu — it is doctrine Claude loads automatically when delegating to Grok, not an action a user runs

### Fixed
- kurofune: results are no longer lost in edge cases — concurrent tasks each get their own result file, and the parser takes the last JSON object grok prints so earlier stray output cannot displace the envelope

## [1.4.10] - 2026-07-18

### Changed
- kurofune: Grok is now called from the main Claude conversation via local MCP tools (`task` / `resume` / `doctor`) instead of a supervisor agent hop — default model is grok-4.5, results always include sessionId and a git snapshot, and full envelopes are saved under a result file so completion is not lost
- shosoin: CLAUDE.md files generated by `/shosoin:setup` now carry each principle as prose with the reasoning that makes it true, instead of a bare list of values

## [1.4.9] - 2026-07-12

### Added
- pixie-dust: New plugin. A skill that fires the moment Claude is about to draw or animate anything in SVG — characters, mascots, spinners, icons, empty states, decorative blobs — and applies the principles that separate lifelike output from the flat machine-made default: asymmetric organic paths instead of perfect circles, layered tinted shadows instead of the flat gray ellipse, anticipation, squash and stretch, phase-shifted follow-through, arcs, designed cubic-bezier easing, all grounded in the animation canon and the major motion design systems, with verified keyframe recipes bundled and an explicit branch to Rive or WebGL where SVG's deformation ceiling is reached

## [1.4.8] - 2026-07-10

### Added
- kurofune: New plugin. Delegates implementation work to xAI's Grok Build running headless as a supervised worker — Claude Code specifies, verifies, and reviews while Grok executes; sessions persist so corrections continue the worker's conversation, and non-overlapping task splits run several workers in parallel

## [1.4.7] - 2026-07-05

### Added
- parallel-universe: New plugin. `/parallel-universe <task>` spins up several independent attempts in isolated worktrees, judges them through different lenses, and grafts the winner with the best of the rest — divergence and selection as one command
- grimoire: New plugin. A spellbook of battle-tested Workflow scripts: `/grimoire:cast` runs a spell against a target, `/grimoire:inscribe` distills your own workflow into a new spell, `/grimoire:index` lists the collection
- shikigami: New plugin. `/shikigami:summon` conjures a fenced autonomous routine that runs on a schedule while you are away — bound by discipline to report back, stay within budget, propose rather than act irreversibly, and accept dismissal
- tsushinbo: New plugin. A report card for your Claude setup: `/tsushinbo:register` turns tasks into graded subjects, `/tsushinbo:exam` has a cold student solve them and fixed graders score them, `/tsushinbo:report` shows how scores moved when your configuration changed
- tengan: New plugin. `/tengan:open` maps a project's visual surfaces — simulators, web apps, video frames, extensions, images — and `/tengan:look` captures screenshots that Claude itself reads and judges against intent

## [1.4.6] - 2026-07-04

### Added
- shosoin: New plugin. `/shosoin:audit` maps every document to its proper track — CLAUDE.md, README, docs/, adr/, references/ — reports misplacements with evidence, and reorganizes only what you approve; `/shosoin:inspect` verifies each document's content against the repository and reports what can no longer be trusted; `/shosoin:setup` bootstraps the four-track structure in a project that has none

### Changed
- adr-keeper: New ADRs now default to `adr/` at the repository root instead of `docs/adr/` — decisions are a first-class track of knowledge, not a subfolder of current-state documentation. Projects with an existing ADR convention are still detected and followed

## [1.4.5] - 2026-07-04

### Added
- handoff-bottle: New plugin. `/handoff-bottle:write` bottles up the session's state, decisions, and next step into a human-readable file, and the next session picks it up automatically on start
- baton: New plugin. When Claude's work is done but a human still has to verify it, `/baton:write` emits a copy-pasteable handoff sheet — prerequisites, steps, what success looks like, and how to roll back
- paste-tube: New plugin. `/paste-tube:send` and `/paste-tube:receive` carry pasted content — reports, reviews, error logs — between sessions as capsules stamped with their source and date
- lexicon: New plugin. Captures the terms you and Claude agree on into a project glossary and replays them into every future session, so a correction made once never has to be made again
- veto-ledger: New plugin. Records rejected directions and the principle behind each rejection, then replays them into future sessions so a declined idea does not return in new clothes
- sensei-notebook: New plugin. Accumulates the conceptual Q&As you found convincing into a notebook Claude consults before re-explaining, with `/sensei-notebook:quiz` for playful review
- constitution-gardener: New plugin. `/constitution-gardener:harvest` mines session transcripts for corrections you keep repeating and drafts them into principles for your CLAUDE.md — you judge and ratify, the gardener only proposes
- idea-forge: New plugin. `/idea-forge:dig` digs your accumulated usage history for recurring manual work and proposes plugin candidates ranked by evidence, deduped against what you already have installed
- dogfood-lab: New plugin. Logs which of your own skills and slash commands actually fire, and `/dogfood-lab:report` reports what never did — so the plugin you built but that never triggers stops hiding
- token-bouncer: New plugin. Watches a session for waste-correlated behavior — repeated agent spawns, the same file read again and again — and quietly warns Claude before the tokens are gone
- mission-control: New plugin. A Stop hook posts the session's actual outcome to Slack (strictly opt-in), and `/mission-control:brief` gathers stalled PRs, failing CI, and pending reviews across repositories into one report
- new-toys: New plugin. `/new-toys:scout` reads Claude Code's latest release notes and translates each new feature into a concrete suggestion for your own setup and plugins
- sketch-first: New plugin. `/sketch-first` interviews you before proposing anything, drawing out the picture in your head and agreeing on a one-page sketch of what to build
- adr-keeper: New plugin. Catches directional decisions made mid-conversation and records them as Architecture Decision Records via `/adr-keeper:record`, so future sessions read the reasoning instead of quietly reversing it
- release-butler: New plugin. `/release-butler:check` inspects whether the code change, the version bump, and the CHANGELOG entry are in sync, and reports mismatches — it checks, it does not fix
- fleet-sync: New plugin. Distributes shared conventions, hooks, and settings fragments from an origin repository to your other projects, and detects drift before it silently accumulates
- embassy: New plugin. `/embassy:draft` translates an institutional document like your CLAUDE.md into the format and length limits of other AI services, so the same values carry across ChatGPT, Gemini, and generic system prompts
- claude-rpg: New plugin. Turns your real usage stats into an adventurer's log — `/claude-rpg:status` unlocks achievements from your actual sessions, and new unlocks earn a quiet word on session start
- omikuji: New plugin. `/omikuji:draw` draws a daily fortune divined not from randomness but from your own recent usage data, once per day

## [1.4.4] - 2026-07-04

### Fixed
- pluginize: Suggestions now actually reach your session. The observation hook had been detecting candidates all along but reported them in a form the harness discards, so no suggestion had ever been delivered

### Changed
- pluginize: Suggestions are fewer and quieter — the hook now requires evidence of reuse visible in the work itself, no longer proposes work that an existing command, skill, or plugin already drove, and raises at most one suggestion per session

## [1.4.3] - 2026-07-04

### Fixed
- broad-review: A nested reviewer agent could misread the forwarded containment note as an instruction to run the whole review again, multiplying one review into dozens of agents across repeated recipes; the forwarded text no longer names the review skill, and each agent now performs only its assigned slice
- broad-review: Agents beneath the review are now spawned with the synchronous flag stated explicitly — on current Claude Code an omitted flag means background, which had let completion notices flood the conversation again despite the containment rule
- broad-review: When Claude Code moves the long-running review delegation to the background, the command now waits for that agent's completion notification and continues the run, noting the conversion in the final report, instead of treating it as an unexpected deviation
- parallel-fix: Teammate helper agents are likewise spawned with the synchronous flag stated explicitly, closing the same omitted-flag path to background execution

## [1.4.2] - 2026-07-03

### Fixed
- broad-review: The delegated review now keeps every nested reviewer agent synchronous and anonymous, so a review no longer floods your conversation with completion notices and team messages that look like they came from another session
- broad-review: Interrupting the review now stops any background agents the delegation had already spawned, instead of leaving them running and notifying you for minutes afterwards
- parallel-fix: Running the command in a session where a previous run's teammates were never stood down now surfaces those teammates and asks you what to do with them, instead of dispatching a second team alongside them
- parallel-fix: Repeated completion notifications from one teammate are no longer each treated as a fresh report, so the coordinator and teammates stay in step instead of talking past each other
- parallel-fix: Teammates no longer spawn named or background helper agents, whose reports would land in your conversation unattributed

## [1.4.1] - 2026-07-01

### Changed
- broad-review: Review output now follows your Claude language setting instead of always being written in Japanese. With Japanese configured the reports read the same as before; with another language configured they now come out in that language

## [1.4.0] - 2026-07-01

### Changed
- myrule-review is now `broad-review`, invoked as `/broad-review`. If you have it enabled, the marketplace carries the rename forward and your enabled-plugins setting moves to the new name the next time Claude Code starts; any reference you wrote to `/myrule-review` needs updating by hand
- team-review-fix is now `parallel-fix`, invoked as `/parallel-fix`. If you have it enabled, the marketplace carries the rename forward and your enabled-plugins setting moves to the new name the next time Claude Code starts; any reference you wrote to `/team-review-fix` needs updating by hand

## [1.3.3] - 2026-06-30

### Changed
- team-review-fix: During a run, its messages to you now stay focused on the results — the issues being addressed, what changed in each file, and the plan decisions — rather than reading out its own evaluation steps and principle checks

## [1.3.2] - 2026-06-28

### Fixed
- team-review-fix: No longer stalls at the end of a run waiting to tear the team down — it confirms teardown and continues into the simplification pass
- team-review-fix: Stops narrating its internal teardown and commit-staging steps to you, so the run's messages stay about the results you act on

## [1.3.1] - 2026-06-27

### Changed
- myrule-review, easter-egg, team-review-fix: Their knowledge skills (`review-policy`, `easter-egg-knowledge`, `team-fix-strategy`) no longer appear in the slash command menu, since they are background knowledge Claude draws on rather than commands you run directly. Use `/myrule-review`, `/easter-egg`, and `/team-review-fix` to invoke these plugins

## [1.3.0] - 2026-06-21

### Added
- ai-company-studio: New `/migrate-company` command that brings a company built before this release back to working order, rewriting its employee call procedure to match the current Claude Code and showing you the changes before applying them. `/company-health-check` now warns when a company needs this

### Changed
- team-review-fix: Now works on current Claude Code again, where agent teams stopped working. Needs Claude Code v2.1.178 or later with `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` set
- ai-company-studio: Companies you generate now run on current Claude Code again. Needs Claude Code v2.1.178 or later with `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` set; existing companies can be updated with the new `/migrate-company` command
- team-review-fix: Bumped to v0.9.0
- ai-company-studio: Bumped to v0.4.0

## [1.2.0] - 2026-06-19

### Added
- pluginize: New plugin. As you work, it quietly watches for reusable structure and, when a candidate surfaces, suggests turning it into a plugin — generating it in an isolated background session so your main conversation stays clean

## [1.1.18] - 2026-06-13

### Changed
- myrule-review: Review delegation now runs as a single synchronous subagent call instead of an agent team — a run completes in fewer turns with lower token use, and no longer requires team/task tool permissions. Requires Claude Code v2.1.172 or later, where subagents can spawn their own subagents
- team-review-fix: The final simplification pass now runs through Claude Code's built-in `/simplify` instead of the `code-simplifier` plugin, so the `code-simplifier` plugin no longer needs to be installed. Requires Claude Code v2.1.154 or later

## [1.1.17] - 2026-05-24

### Fixed
- myrule-review: Review delegation now reliably reaches the `code-review` plugin's skill rather than silently running Claude Code's new built-in `/code-review` command, by pinning the reference to the plugin-qualified skill name
- team-review-fix: A completed run no longer re-runs itself on the same input after finishing — the wait between teammate turns no longer schedules a wake-up that re-invokes the command, and a re-invocation that still occurs is detected and exits without re-creating the team

### Changed
- myrule-review: Bumped to v0.8.2
- team-review-fix: The final simplification pass is now delegated to the `code-simplifier:code-simplifier` agent from the `code-simplifier` plugin distributed by Anthropic on the `claude-plugins-official` marketplace. If that plugin is not installed, the pass is skipped and the skip is reported in the completion summary with enough detail to distinguish a genuine missing-plugin outcome from an invocation-name mistake
- team-review-fix: Bumped to v0.7.0

## [1.1.16] - 2026-05-19

### Fixed
- myrule-review: A review run no longer stalls or reports an incomplete review as finished — completion is now determined from the review report file rather than a task-status check that could fail even after the review was done

### Changed
- myrule-review: Bumped to v0.8.1

## [1.1.15] - 2026-05-19

### Fixed
- myrule-review: Review findings are now delivered through the review report file instead of a message, so a run no longer ends with the command holding only a completion notice and no findings

### Changed
- myrule-review: Bumped to v0.8.0

## [1.1.14] - 2026-05-12

### Added
- goal-architect: New plugin. `/goal-architect:propose-goal` helps formulate a `/goal` completion condition by observing the project, confirming intent in plain language, and translating it into a transcript-verifiable check. Includes a Constitution document describing the reasoning behind every judgment

## [1.1.13] - 2026-05-04

### Added
- team-review-fix: A simplification pass now runs after teammate fixes are verified, reviewing the team's commit range for reuse, quality, and efficiency and adding follow-up commits for anything it finds

### Changed
- team-review-fix: Bumped to v0.6.0

## [1.1.12] - 2026-05-03

### Fixed
- myrule-review: Prevented duplicate teammate spawn that could occur when the command was re-entered during the wait for review findings
- team-review-fix: Hardened teammate coordination to eliminate the staging-index race that could produce commits whose message and contents disagreed

### Changed
- myrule-review: Bumped to v0.7.2
- team-review-fix: Bumped to v0.5.1

## [1.1.11] - 2026-05-02

### Fixed
- myrule-review: Bumped to v0.7.1

## [1.1.10] - 2026-04-30

### Added
- myrule-review: C-9 added — findings must be verifiable in the current PR HEAD diff. Issues whose evidence lies only in `git log -p`, `git blame`, or past PR comments can describe code already removed or rewritten in HEAD, and their cited line numbers can refer to a past state. Verification uses the problematic code fragment, not the line number, since line numbers shift between past states and HEAD
- myrule-review: New Step 4 — verify each teammate finding against the current diff and discard those whose code fragment is absent. Lateral check shifted to Step 5; Output to Step 6; Report completion to Step 7
- myrule-review: Review report now records the count of findings discarded as resolved in current HEAD, so the reader can tell that filtering occurred
- team-review-fix: New Constitution chapter "Discipline at the staging boundary" (C-15) covering the shared-staging-index hazard, path-only `git add`, hunk staging, and `git diff --cached --stat` verification before commit. Derived from PR #55 incident lessons
- team-review-fix: New Constitution chapter "The limits of cooperative messaging" (C-16) explaining that `SendMessage(to="*")` is a notification rather than an interrupt, and prescribing ACK-then-recover during incidents
- team-review-fix: Verification axis (C-14) added — every commit must contain only files within its author's assigned scope, verified via `git show --stat <hash>` immediately on commit report
- team-review-fix: Step 7.5 incident-recovery procedure added (broadcast stop, await ACKs, re-read `git log` before destructive steps, prefer soft-reset / reword-rebase by situation)
- team-fix-strategy: Three teammate rules added to Required Rules — explicit-path staging, hunk staging for shared files, pre-commit `git diff --cached --stat` confirmation. Each carries a why clause

### Changed
- myrule-review: Bumped to v0.7.0
- team-review-fix: Constitution renamed to Principles and rewritten from numbered MUST/SHOULD rules to prose style. Each anchor (C-0 through C-16) now occupies its own `### C-N: <summary>` section so that one anchor maps to exactly one passage, matching the myrule-review convention. This restores discrete reference for RLAIF self-critique while keeping the prose form
- team-review-fix: Bumped to v0.5.0

## [1.1.9] - 2026-04-01

### Changed
- myrule-review: Constitution rewritten from numbered imperative rules to prose style. Each principle explains why before stating what. Anchor IDs retained in headings for cross-reference and RLAIF self-evaluation
- myrule-review: Added C-8. New output file `notes/pr{N}-review-comments.md` organizes findings by file as a table of comment drafts. Each comment contains current state, concrete problem scenario, and fix direction as flowing prose
- myrule-review: Step 5 split into 5a (review report) and 5b (review comments)
- myrule-review: Delegation changed from Agent tool to AgentTeams. Teammate has access to plugins and skills, resolving the issue where subagents failed to load `code-review:code-review`
- myrule-review: C-2 updated. Teammate has access to installed plugins but does not know which to use unless told
- myrule-review: Step 2 restructured into Purpose, Method, Review criteria, Output constraints sections for the teammate prompt
- myrule-review: "pattern" replaced with "structural reason" throughout to avoid biasing the lateral check toward text search

### Fixed
- myrule-review: C-8 expanded to cover table cell rendering integrity. Explains why misrendered comments mislead readers, names pipe and backslash as the structural characters that silently truncate cell content
- myrule-review: C-8 now includes a falsifiable check for C-0 self-verification. The number of issues in the review-comments file must match the review report, making omissions detectable

## [1.1.8] - 2026-03-25

### Changed
- myrule-review: C-5 rewritten from negative ("must not default to a single technique") to positive ("determine what evidence confirms the pattern, then choose the method capable of finding it") — guides the decision process rather than only prohibiting the wrong outcome
- myrule-review: Step 4 lateral check now separates evidence determination from search execution as distinct substeps
- myrule-review: Bumped to v0.5.1

## [1.1.7] - 2026-03-24

### Changed
- myrule-review: Delegation changed from Skill tool (prompt expansion) to Agent tool (subagent) — structurally ensures control returns after code review, eliminating the class of "workflow stops mid-execution" failures
- myrule-review: Constitution consolidated from 9 principles (C-0 to C-8) to 8 (C-0 to C-7) — removed C-4 intermediate output prohibition (no longer needed since Agent tool returns control by design)
- myrule-review: C-2 generalized from Skill-specific to delegation-agnostic — "delegate operates in isolated context" applies regardless of delegation mechanism
- myrule-review: C-3 simplified — completion definition retained, workflow interruption safeguards removed (structurally resolved)
- myrule-review: Bumped to v0.5.0

## [1.1.6] - 2026-03-23

### Changed
- myrule-review: C-3 now defines completion positively — command is complete only when output file is written, making C-0 self-verification falsifiable
- myrule-review: C-4 rewritten from negative ("must not interrupt") to positive ("execute continuously until file is written") with intermediate output prohibition to eliminate false completion signals
- myrule-review: Bumped to v0.4.2

## [1.1.5] - 2026-03-23

### Changed
- team-review-fix: C-3 rewritten — issue scope is defined by presence in input, not by issue type or what kind of change it requires. Unilateral exclusion prohibited; must ask user if an issue appears not actionable
- team-review-fix: Bumped to v0.4.2

## [1.1.4] - 2026-03-22

### Changed
- myrule-review: Added C-0 (Self-Verification) — after each step, verify actions against relevant Constitution principles before proceeding. Principles not tested against actual behavior are inert; this makes them operative (RLAIF)
- myrule-review: Bumped to v0.4.1
- team-review-fix: Added C-0 (Self-Verification) — same principle as myrule-review
- team-review-fix: Renamed Self-Critique Checkpoints to "Preconditions" — these are prerequisite checks for the next step, distinct from C-0's principle-based self-verification
- team-review-fix: Bumped to v0.4.1

## [1.1.3] - 2026-03-22

### Changed
- team-review-fix: Added Verification section to Constitution — C-9 (judge by actual output, not self-reports), C-10 (approved plan is a contract; deviations are unapproved changes)
- team-review-fix: Rewrote C-7/C-8 from symptom-specific checklists to root-cause principles
- team-review-fix: Step 8 changed from "Self-Critique Checkpoint" to "Verify Outcomes" — diff-based outcome verification instead of compliance checklist
- team-review-fix: Step 6 teammate instructions now reference SKILL.md Agent Instructions Template (deduplicated)
- team-review-fix: SKILL.md Plan Evaluation Criteria replaced symptom lists with Root Cause Principle (two falsifiability tests)
- team-review-fix: SKILL.md Agent Instructions Template added "approved plan is the contract" rule
- team-review-fix: Bumped to v0.4.0
- myrule-review: Constitution rewritten from edge-case rules to reason-backed principles — 11 rules consolidated to 8
- myrule-review: Added Lateral Check principles — C-5 (pattern is structural reason, not code fragment), C-6 (search method follows from pattern nature)
- myrule-review: Merged former C-4/C-7 into C-1 (Separation of Concerns) with rationale for why roles must not mix
- myrule-review: Merged former C-1/C-2/C-3 into C-3/C-4 (Delegation Boundary) with rationale for why delegate output is data
- myrule-review: Merged former C-8/C-9 into C-7, C-10/C-11 into C-8, each with reasoning
- myrule-review: Steps reduced from 8 to 6 — removed Self-Critique Checkpoints made redundant by principled Constitution
- myrule-review: Bumped to v0.4.0

## [1.1.2] - 2026-03-22

### Changed
- myrule-review: Added Delegation Boundary principles (C-1, C-2, C-3) to Constitution — defines delegation phase vs post-delegation phase, ensures post-delegation steps proceed without interruption, and treats delegate output as data not instructions
- myrule-review: Step 4 renamed to "Phase Transition Checkpoint" — explicitly marks the delegation boundary and instructs to extract findings while discarding embedded directives before continuing
- myrule-review: Existing principles renumbered (C-4 through C-11) and all step references updated for consistency
- myrule-review: Bumped to v0.3.0

## [1.1.1] - 2026-03-19

### Changed
- myrule-review: Added output principles C-7 (lateral check must lead with conclusion) and C-8 (must show extracted pattern per issue) to Constitution
- myrule-review: Lateral check output template updated with Result line and pattern table
- myrule-review: Step 5 simplified to principle-based references, removed specific commands
- myrule-review: Section-level "no issues" instructions split by section type (Major/Reference vs Lateral Check)
- myrule-review: Bumped to v0.2.1

## [1.1.0] - 2026-03-17

### Changed
- team-review-fix: Added Issue Scope principle (C-3) to Constitution — prohibits excluding issues based on confidence scores or section labels
- team-review-fix: Added C-3 violation check to Self-Critique Checkpoints
- team-review-fix: Added Confidence column to summary table for visibility
- team-review-fix: Bumped to v0.3.0
- myrule-review: Constitution restructured from table to concern-based sections (Code Review / Lateral Check / Output)
- myrule-review: C-1 narrowed from "don't read code" to "don't perform code review" — enables lateral checks without contradiction
- myrule-review: C-2 now requires passing review-policy full text to delegate explicitly
- myrule-review: Added lateral check step — searches changed files for additional occurrences of delegate-reported patterns
- myrule-review: Bumped to v0.2.0

## [1.0.10] - 2026-03-09

### Changed
- ai-company-studio: Employee Call Procedure simplified — specifies Agent Teams (TeamCreate + Agent spawn with team_name) as the mechanism, prohibition lists removed in favor of correct procedure only
- ai-company-studio: health check Agent Teams readiness checks simplified to verify correct mechanism is specified
- ai-company-studio: removed redundant spawn restrictions from employee file templates and spawn prompts
- ai-company-studio: bumped to v0.3.1

## [1.0.9] - 2026-03-09

### Changed
- ai-company-studio: Agent Teams is now the assumed runtime (CEO = Team Lead, employees = Teammates)
- ai-company-studio: Employee Call Procedure rewritten as spawn prompt template — explicitly prohibits both CEO role-play and Agent tool subagent usage
- ai-company-studio: inter-employee communication uses Agent Teams direct messages (not CEO relay)
- ai-company-studio: employee files include Collaboration section and spawn restriction in Boundaries
- ai-company-studio: design-principles.md updated for Agent Teams spawn and direct messaging
- ai-company-studio: health check category 1 now includes Agent Teams readiness checks
- ai-company-studio: startup command changed to `claude --agent-teams`
- ai-company-studio: bumped to v0.3.0

## [1.0.8] - 2026-03-09

### Fixed
- ai-company-studio: SKILL.md phase count corrected (5 → 6) to match actual implementation
- ai-company-studio: Phase 4f description now includes growth stage triggers as a required section
- ai-company-studio: CLAUDE.md template standup step 3 aligned with operations.md template wording
- ai-company-studio: bumped to v0.2.1

## [1.0.7] - 2026-03-08

### Added
- ai-company-studio plugin — design and generate AI-only companies as repositories
- ai-company-studio: `/company-health-check` command — diagnose existing AI company repositories with 6-category analysis
- ai-company-studio: `company-health-check` skill — structural integrity, activity, scale alignment, policy health, knowledge management, growth readiness
- ai-company-studio: growth stage triggers in operations.md template ("Signs You're Ready for the Next Stage")

### Changed
- ai-company-studio: governing principles integrated into both skills as constitutional AI behavior (replaces separate Prohibitions sections)
- ai-company-studio: bumped to v0.2.0

## [1.0.6] - 2026-03-06

### Changed
- team-review-fix: Constitution restructured by concern area (Your Role / Task Splitting / Plan Review / Implementation Rules)
- team-review-fix: Plan review changed to streaming — reviews each plan as it arrives instead of waiting for all plans
- team-review-fix: Bumped to v0.2.0

## [1.0.5] - 2026-03-06

### Added
- team-review-fix plugin — delegate review feedback fixes to an agent team with file-based task splitting

## [1.0.4] - 2026-02-11

### Added
- easter-egg plugin — plant delightful easter eggs in your codebase

## [1.0.3] - 2026-02-10

### Added
- myrule-review plugin — custom coding standards code review with local Japanese output

## [1.0.2] - 2026-01-06

### Added
- my-favorite-mcp plugin — frequently used MCP servers collection

## [1.0.1] - 2025-12-31

### Added
- gas-deploy plugin — Google Apps Script deployment management with clasp

## [1.0.0] - 2025-12-31

### Added
- Initial release
