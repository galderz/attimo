#!/usr/bin/env bash
# Refresh manual/agent-skills from https://github.com/addyosmani/agent-skills (the skills of the
# manual way of working; see manual/README.md). Run from anywhere in the repository.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
git clone --depth=1 https://github.com/addyosmani/agent-skills.git "$tmpdir/agent-skills"

rm -rf manual/agent-skills
mkdir -p manual/agent-skills
cp -R "$tmpdir/agent-skills/skills/"* manual/agent-skills/

git add manual/agent-skills
git commit -m "Update agent skills"
