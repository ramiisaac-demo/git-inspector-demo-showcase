#!/usr/bin/env bash
# Generates the git-inspector demo showcase repository: a deliberately messy
# Git repository that triggers findings across many check categories. Fully
# deterministic: fixed dates, fixed content, fixed authors. Everything here is
# synthetic — the "credentials" are placeholders that only exist to exercise
# secret-shaped checks.
set -euo pipefail
DIR="${1:?target dir}"
rm -rf "$DIR" && mkdir -p "$DIR" && cd "$DIR"
git init -q -b main

commit() { # commit <iso-date> <author-name> <author-email> <message>
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" \
  git -c user.name="$2" -c user.email="$3" commit -q -m "$4"
}

# 1. Reasonable start (old history for stale/age signals)
cat > README.md << 'EOF'
# acme-payments

Legacy payments service. See docs/ for setup.
EOF
mkdir -p src docs
echo "export const add = (a, b) => a + b;" > src/math.js
git add -A
commit "2025-01-10T09:00:00" "Dev One" "dev1@acme.test" "feat: initial payments service"

# 2. Committed environment file (environment-config + credential-shaped content)
cat > .env << 'EOF'
DB_HOST=db.internal
DB_PASSWORD=hunter2-prod-db
API_KEY=acme_live_0123456789abcdef0123456789abcdef
EOF
git add .env
commit "2025-01-15T10:00:00" "Dev One" "dev1@acme.test" "add env"

# 3. Committed build artifact + vendored dependency file (cicd)
mkdir -p node_modules/left-pad dist
echo "module.exports = s => s;" > node_modules/left-pad/index.js
echo "console.log('bundled')" > dist/bundle.js
git add -A
commit "2025-02-01T11:00:00" "Dev One" "dev1@acme.test" "checkpoint"

# 4. Ancient dependencies, no lockfile (dependencies + cicd/missing-lockfiles)
cat > package.json << 'EOF'
{
  "name": "acme-payments",
  "version": "0.0.1",
  "dependencies": {
    "express": "3.0.0",
    "lodash": "2.4.2",
    "request": "2.30.0"
  }
}
EOF
git add package.json
commit "2025-02-10T12:00:00" "Dev Two" "dev2@acme.test" "deps"

# 5. SVN migration artifact (migration) + legacy ignore file (lifecycle)
mkdir -p .svn-backup
echo "svn metadata backup" > .svn-backup/entries
echo "*.log" > .cvsignore
git add -A
commit "2025-03-01T09:30:00" "Dev Two" "dev2@acme.test" "migrated from svn (keep backup just in case)"

# 6. Large binary (performance/large-files)
dd if=/dev/urandom of=assets/training-data.bin bs=1024 count=6144 2>/dev/null || { mkdir -p assets && dd if=/dev/urandom of=assets/training-data.bin bs=1024 count=6144 2>/dev/null; }
git add -A
commit "2025-03-20T14:00:00" "Dev One" "dev1@acme.test" "Added stuff"

# 7. Duplicate files (duplication)
mkdir -p src/utils lib
cp src/math.js src/utils/math-copy.js
cp src/math.js lib/math.js
git add -A
commit "2025-04-05T15:00:00" "Dev One" "DEV1@ACME.TEST" "copy helpers around"

# 8. Author identity conflict (team) — same human, different identity strings
echo "export const sub = (a, b) => a - b;" >> src/math.js
git add -A
commit "2025-04-18T16:00:00" "dev one" "dev.one@acme.test" "fix"

# 9. Bad commit-message streak (workflow/commit-message-format)
for i in 1 2 3; do
  echo "tweak $i" >> docs/notes.txt
  git add docs/notes.txt
  commit "2025-05-0${i}T10:0${i}:00" "Dev Two" "dev2@acme.test" "WIP"
done

# 10. Stale branches (workflow/stale-branches) — old committer dates, pushed as refs
for b in feature/checkout-v2 feature/ledger-rewrite fix/rounding hotfix/tls bug/timezone experiment/ml-fraud; do
  git branch -q "$b"
done
# Give each stale branch one distinguishing old commit
n=0
for b in feature/checkout-v2 feature/ledger-rewrite fix/rounding hotfix/tls bug/timezone experiment/ml-fraud; do
  n=$((n+1))
  git checkout -q "$b"
  echo "branch work $n" > "docs/branch-$n.txt"
  git add -A
  commit "2025-06-0${n}T09:00:00" "Dev Two" "dev2@acme.test" "start $b"
done
git checkout -q main

# 11. Non-semver tag + an orphan semver tag (workflow/non-semver-tags)
GIT_COMMITTER_DATE="2025-06-15T09:00:00" git tag release-final-FINAL-2
GIT_COMMITTER_DATE="2025-06-15T09:01:00" git tag v0.1.0

# 12. A weak .gitignore added late (cicd/bad-gitignore — too little, too late)
echo "*.tmp" > .gitignore
git add .gitignore
commit "2025-07-01T09:00:00" "Dev One" "dev1@acme.test" "gitignore"

# 13. Recent-ish commit so the repo is not read as fully abandoned
echo "## Setup" >> README.md
git add README.md
commit "2026-05-20T09:00:00" "Dev One" "dev1@acme.test" "docs: setup section"

echo "generated at $DIR"
