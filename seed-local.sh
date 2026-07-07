#!/usr/bin/env bash
# Recreates the LOCAL-ONLY mess after a fresh clone, so a scan of this
# repository demonstrates working-tree and local-branch findings too.
# Everything is synthetic. Run from the repository root after cloning.
set -euo pipefail

# Local tracking branches for every remote branch (stale-branch findings
# come from their old committer dates).
git fetch origin --quiet
for b in $(git branch -r | grep -v HEAD | sed 's|origin/||'); do
  git branch --track "$b" "origin/$b" 2>/dev/null || true
done

# Uncommitted working-tree changes.
echo "temp scratch $(date +%s)" > scratch.tmp
echo "console.log('debug');" >> src/math.js

# A local-only commit on a side branch (unpushed-changes).
git checkout -q -b local/experiment
echo "local only" > local-note.txt
git add local-note.txt
git -c user.name="Dev Three" -c user.email="dev3@acme.test" commit -qm "try something locally"
git checkout -q main

echo "Local mess seeded. Now run: git-inspector scan"
