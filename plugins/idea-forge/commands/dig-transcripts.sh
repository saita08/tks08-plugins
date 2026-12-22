#!/usr/bin/env bash
# idea-forge: sample recent transcripts for recurring manual work.
#
# Selects transcripts newer than the cursor (capped), and for each asks a
# lightweight `claude -p` call to spot recurring manual procedures or hand-run
# sequences that look like they want automation. Prints the findings as JSON.
#
# The set of transcripts already sampled lives in state.json under
# "sampled_transcripts" and the batch is staged into "pending_transcripts" for
# dig-commit.sh. Reading everything each run would be a bug: transcripts reach
# hundreds of megabytes.
#
# A transcript that could not be read is taken back out of the staged batch, so
# the next dig selects it again. After three failures it is given up on, so that
# it cannot hold a slot in every batch. When the whole batch failed, the cause is
# more likely a login, a limit or the network, so that counts a third as much.

set -euo pipefail

# --- Recursion guard -------------------------------------------------------
# This script calls `claude -p`, itself a Claude Code session firing its own
# hooks. The guard variable is inherited by the child, so a nested idea-forge
# sampling exits immediately.
if [ -n "${IDEA_FORGE_GUARD:-}" ]; then
  printf '{"manual_work":[],"sampled":0,"failed":[],"gave_up":[]}\n'
  exit 0
fi

DEFAULT_CAP=12

cap="$DEFAULT_CAP"
if [ "${1:-}" ] && printf '%s' "$1" | grep -Eq '^[0-9]+$' && [ "$1" -gt 0 ]; then
  cap="$1"
fi

state_dir="${HOME}/.claude/idea-forge"
state_file="${state_dir}/state.json"
projects_dir="${HOME}/.claude/projects"

# --- Select the batch and stage it -----------------------------------------
batch="$(
  python3 - "$state_file" "$projects_dir" "$cap" <<'PY'
import json, os, sys, glob

state_file, projects_dir, cap = sys.argv[1], sys.argv[2], int(sys.argv[3])

cursor = {}
if os.path.exists(state_file):
    try:
        with open(state_file, encoding="utf-8") as f:
            cursor = json.load(f) or {}
    except Exception:
        cursor = {}

sampled = cursor.get("sampled_transcripts", {}) if isinstance(cursor, dict) else {}

candidates = []
if os.path.isdir(projects_dir):
    for path in glob.glob(os.path.join(projects_dir, "*", "*.jsonl")):
        try:
            mtime = os.path.getmtime(path)
        except OSError:
            continue
        seen = sampled.get(path)
        if seen is None or mtime > float(seen) + 0.5:
            candidates.append((path, mtime))

candidates.sort(key=lambda t: t[1])  # oldest-first, capped
batch = candidates[:cap]

# Stage the batch.
os.makedirs(os.path.dirname(state_file), exist_ok=True)
staged = dict(cursor) if isinstance(cursor, dict) else {}
staged["sampled_transcripts"] = sampled
staged["pending_transcripts"] = {p: m for (p, m) in batch}
try:
    with open(state_file, "w", encoding="utf-8") as f:
        json.dump(staged, f, indent=2)
except Exception:
    pass

for p, _ in batch:
    print(p)
PY
)"

manual_json="[]"
sampled_count=0
failed_paths=()

if [ -n "$batch" ]; then
  # Accumulate findings across the sampled transcripts.
  tmp_findings="$(mktemp)"
  trap 'rm -f "$tmp_findings"' EXIT
  printf '[' > "$tmp_findings"
  first=1

  # The Anthropic API requires the top-level structured-output schema to be an
  # object, not an array (a bare array schema is rejected with a 400). The
  # patterns array is wrapped under "patterns"; the parse reads
  # structured_output.patterns.
  schema='{"type":"object","properties":{"patterns":{"type":"array","items":{"type":"object","properties":{"pattern":{"type":"string"},"evidence":{"type":"string"}},"required":["pattern","evidence"],"additionalProperties":false}}},"required":["patterns"],"additionalProperties":false}'

  while IFS= read -r tpath; do
    [ -n "$tpath" ] || continue
    [ -f "$tpath" ] || continue
    project="$(basename "$(dirname "$tpath")")"

    turns="$(
      python3 - "$tpath" <<'PY'
import sys, json
path = sys.argv[1]
out = []
try:
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                d = json.loads(line)
            except Exception:
                continue
            if not isinstance(d, dict):
                continue
            if d.get("type") not in ("user", "assistant"):
                continue
            if d.get("isMeta"):
                continue
            msg = d.get("message")
            if not isinstance(msg, dict):
                continue
            content = msg.get("content")
            text = ""
            if isinstance(content, str):
                text = content
            elif isinstance(content, list):
                for b in content:
                    if isinstance(b, dict) and b.get("type") == "text":
                        text += b.get("text") or ""
            text = " ".join(text.split())
            if not text:
                continue
            if text.startswith("<command-") or text.startswith("<local-command"):
                continue
            if len(text) > 1000:
                text = text[:1000]
            out.append(f'{d.get("type")}: {text}')
except Exception:
    sys.exit(1)
print("\n".join(out[-100:]))
PY
    )" || { failed_paths+=("$tpath"); continue; }

    # Read, and nothing was said in it.
    [ -n "$turns" ] || { sampled_count=$((sampled_count + 1)); continue; }

    prompt="You are reading one Claude Code session for RECURRING MANUAL WORK — hand-run procedures or step sequences the user drove manually that look like they want automation. Report only patterns with a repeatable shape, not one-off tasks.

For each pattern found:
- pattern: a one-line description of the repeatable manual procedure.
- evidence: a short quote or paraphrase from the session showing it happening.

Do NOT report:
- Work already carried out by an existing slash command, skill, or plugin.
- One-off implementation, a feature or bugfix whose steps follow from the task.
- Work whose subject is building/testing/debugging a plugin or skill.
- Anything you cannot ground in a concrete moment in the session.

Judge from evidence, not plausibility. Return an empty array if nothing clearly recurring and manual is present.

Session turns:
$turns"

    # The sampler is an observer: the transcript it reads is untrusted input, so
    # the session it runs in gets no tools at all (--tools "") and no MCP servers
    # (--strict-mcp-config with no --mcp-config, which also keeps plugin MCP
    # servers out). Allowing nothing is the design because a deny-list cannot name
    # tools it does not know about. The prompt goes in on stdin because a long
    # session exceeds the size limit of a single command-line argument.
    result_json="$(
      printf '%s' "$prompt" | IDEA_FORGE_GUARD=1 claude -p \
        --model haiku \
        --json-schema "$schema" \
        --output-format json \
        --tools "" \
        --strict-mcp-config \
        2>/dev/null || true
    )"

    [ -n "$result_json" ] || { failed_paths+=("$tpath"); continue; }

    items="$(
      printf '%s' "$result_json" | python3 -c '
import sys, json
project = sys.argv[1]
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(1)
so = d.get("structured_output") if isinstance(d, dict) else None
events = so.get("patterns") if isinstance(so, dict) else None
if not isinstance(events, list):
    sys.exit(1)
out = []
for e in events:
    if not isinstance(e, dict):
        continue
    out.append(json.dumps({
        "pattern": e.get("pattern", ""),
        "evidence": e.get("evidence", ""),
        "project": project,
    }))
print("\n".join(out))
' "$project"
    )" || { failed_paths+=("$tpath"); continue; }
    sampled_count=$((sampled_count + 1))

    while IFS= read -r item; do
      [ -n "$item" ] || continue
      if [ "$first" -eq 1 ]; then
        first=0
      else
        printf ',' >> "$tmp_findings"
      fi
      printf '%s' "$item" >> "$tmp_findings"
    done <<< "$items"
  done <<< "$batch"

  printf ']' >> "$tmp_findings"
  manual_json="$(cat "$tmp_findings")"
fi

python3 -c '
import json, os, sys
manual = json.loads(sys.argv[1]) if sys.argv[1] else []
sampled, state_file, failed = int(sys.argv[2]), sys.argv[3], sys.argv[4:]
GIVE_UP_AT = 9  # a failure weighs 3, or 1 when the whole batch failed
gave_up = []
try:
    with open(state_file, encoding="utf-8") as f:
        state = json.load(f)
    pending = state.get("pending_transcripts", {})
    before = state.get("failed_attempts", {})
    # A transcript in this batch that did not fail starts over at zero.
    attempts = {p: n for p, n in before.items() if p not in pending}
    outage = bool(pending) and all(p in failed for p in pending)
    for path in failed:
        n = before.get(path, 0) + (1 if outage else 3)
        if n < GIVE_UP_AT:
            attempts[path] = n
            pending.pop(path, None)
        else:
            gave_up.append(path)
    state["failed_attempts"] = attempts
    tmp = state_file + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(state, f, indent=2)
    os.replace(tmp, state_file)
except Exception:
    pass
print(json.dumps({"manual_work": manual, "sampled": sampled, "failed": [p for p in failed if p not in gave_up], "gave_up": gave_up}))
' "$manual_json" "$sampled_count" "$state_file" ${failed_paths[@]+"${failed_paths[@]}"}
