#!/usr/bin/env bash
# Install the shared Git hooks from lessons 02 and 03 into the current repository.
#
# What it does (the same steps as lesson 02, blocks 3 and 4, with the
# merge and revert fix from lesson 03, block 2):
#   1. writes .githooks/pre-commit  (refuses to commit a .env file)
#   2. writes .githooks/commit-msg  (checks the Conventional Commits rules)
#   3. adds ".githooks/* text eol=lf" to .gitattributes
#   4. runs: git config core.hooksPath .githooks
#   5. stages the files, with the execute permission recorded inside Git
#
# It does not commit. Review with "git status", then commit, for example:
#   git commit -m "build: share git hooks with the team"
#
# Usage, from anywhere inside a Git repository (Git Bash on Windows):
#   curl -fsSL https://cce5051-2026-lab.github.io/cdc-5001/scripts/install-hooks.sh | bash
# To replace hooks that already exist:
#   curl -fsSL https://cce5051-2026-lab.github.io/cdc-5001/scripts/install-hooks.sh | bash -s -- --force

set -euo pipefail

force=no
if [ "${1:-}" = "--force" ]; then
  force=yes
fi

# Work from the top folder of the repository.
if ! root=$(git rev-parse --show-toplevel 2>/dev/null); then
  echo "install-hooks: this is not a Git repository. Run 'git init' first." >&2
  exit 1
fi
cd "$root"

mkdir -p .githooks

# write_hook NAME: copies the text on standard input into .githooks/NAME
write_hook() {
  local file=".githooks/$1"
  if [ -e "$file" ] && [ "$force" = no ]; then
    echo "  kept     $file (already there; use --force to replace it)"
    cat > /dev/null
    return
  fi
  cat > "$file"
  chmod +x "$file"
  echo "  wrote    $file"
}

echo "Installing hooks in $root"

write_hook pre-commit <<'EOF'
#!/bin/sh
# Stop the commit if a .env file is staged.
if git diff --cached --name-only | grep -q '\.env$'; then
  echo "pre-commit: .env files hold secrets. Unstage it with: git restore --staged .env"
  exit 1
fi
EOF

write_hook commit-msg <<'EOF'
#!/bin/sh
# Check the first line of the commit message.
# $1 is the path of the file that holds the message.
pattern='^(feat|fix|docs|style|refactor|test|chore|ci|build|perf|revert)(\([a-z0-9-]+\))?!?: [a-z](.*[^.])?$'
first_line=$(head -n 1 "$1" | tr -d '\r')    # tr removes Windows line endings
case "$first_line" in
  "Merge "*|"Revert "*) exit 0 ;;   # messages that Git writes itself
esac
if ! echo "$first_line" | grep -Eq "$pattern"; then
  echo "commit-msg: \"$first_line\" does not follow our commit rules."
  echo "  Format:  type(scope): subject      (the scope is optional)"
  echo "  Subject: starts with a lower-case letter, no full stop at the end"
  echo "  Example: feat(calc): add a divide function"
  exit 1
fi
EOF

# Check out the hooks with LF line endings on every machine.
rule='.githooks/* text eol=lf'
if [ -f .gitattributes ] && grep -qxF "$rule" .gitattributes; then
  echo "  kept     .gitattributes (rule already there)"
else
  # Start on a new line if the file does not end with one.
  if [ -s .gitattributes ] && [ -n "$(tail -c 1 .gitattributes)" ]; then
    echo >> .gitattributes
  fi
  echo "$rule" >> .gitattributes
  echo "  updated  .gitattributes"
fi

# Tell Git to run hooks from .githooks.
git config core.hooksPath .githooks
echo "  set      core.hooksPath = .githooks"

# Stage the files, and record the execute permission inside Git
# (needed when the hooks are committed from Windows).
git add .gitattributes .githooks/pre-commit .githooks/commit-msg
git add --chmod=+x .githooks/pre-commit .githooks/commit-msg
echo "  staged   .gitattributes and both hooks"

cat <<'EOF'

Done. Next:
  git status
  git commit -m "build: share git hooks with the team"

Teammates turn the hooks on once, after cloning:
  git config core.hooksPath .githooks
EOF
