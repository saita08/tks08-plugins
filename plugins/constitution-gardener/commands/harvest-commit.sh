#!/usr/bin/env bash
# constitution-gardener: advance the cursor after a harvest completes.
#
# Folds the "pending" batch staged by harvest-select.sh into "processed", so the
# next harvest starts where this one stopped. Run this whether or not any
# proposal survived: the sessions were read either way, and re-reading them
# next time would waste work and resurface declined candidates.
#
# Arguments: paths of sessions whose extraction failed. They were not read, so
# they are left out of "processed" and the next harvest selects them again. A
# session that fails three times is given up on, so that it cannot hold a slot
# in every batch; its path is printed. When the whole batch failed, the cause is
# more likely a login, a limit or the network, so that counts a third as much.

set -euo pipefail

state_dir="${HOME}/.claude/constitution-gardener"
state_file="${state_dir}/state.json"

[ -f "$state_file" ] || exit 0

python3 - "$state_file" "$@" <<'PY'
import json, os, sys

state_file = sys.argv[1]
failed = set(sys.argv[2:])
GIVE_UP_AT = 9  # a failure weighs 3, or 1 when the whole batch failed
try:
    with open(state_file, encoding="utf-8") as f:
        state = json.load(f) or {}
except Exception:
    sys.exit(0)

processed = state.get("processed", {}) or {}
pending = state.get("pending", {}) or {}
attempts = state.get("failed_attempts", {}) or {}

outage = bool(pending) and all(p in failed for p in pending)

# Merge the pending batch in, keeping the newest mtime seen per file.
for path, mtime in pending.items():
    if path in failed:
        attempts[path] = attempts.get(path, 0) + (1 if outage else 3)
        if attempts[path] < GIVE_UP_AT:
            continue
        print(f"gave up after repeated failures: {path}")
    attempts.pop(path, None)
    prev = processed.get(path)
    processed[path] = max(float(mtime), float(prev)) if prev is not None else float(mtime)

state["processed"] = processed
state["pending"] = {}
state["failed_attempts"] = attempts

import datetime
state["last_harvest"] = datetime.datetime.now(datetime.timezone.utc).isoformat()

tmp = state_file + ".tmp"
try:
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(state, f, indent=2)
    os.replace(tmp, state_file)
except Exception:
    pass
PY
