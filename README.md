# acme-payments

Legacy payments service. See docs/ for setup.
## Setup

## What this repository is

A deliberately messy Git repository used to demonstrate [git-inspector](https://github.com/ramiisaac/git-inspector). Every problem in here is synthetic and planted on purpose: committed environment files, ancient dependencies with no lockfile, committed build artifacts and vendored node_modules, an SVN migration leftover, a 6 MB binary, duplicated source files, conflicting author identities, WIP-grade commit messages, six stale branches, and a non-semver tag.

## Try it

```bash
git clone https://github.com/ramiisaac-demo/git-inspector-demo-showcase
cd git-inspector-demo-showcase
./seed-local.sh          # recreates the local-only mess (untracked files, stale local branches)
npx @git-inspector/cli scan
```

Expect findings across 12+ categories: team, cicd, workflow, migration, lifecycle, local-state, sync, security, backup, remote-config, dependencies, and collaboration.

## Regenerating

`generate.sh` rebuilds this entire repository deterministically (fixed dates, authors, content). If the seeding changes, regenerate and force-push; the repo IS the fixture.

Nothing in this repository is a real credential, real dependency choice, or real person.
