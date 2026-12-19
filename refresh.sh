#!/bin/bash
# Refresh the profile card and push it if anything changed.
# Run daily by a launchd agent from a dedicated clone; needs a logged-in gh CLI.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/bin:/bin"
cd "$(dirname "$0")"

# The agent can fire right after wake, before the network is up.
curl -sS -o /dev/null --retry 10 --retry-delay 15 --retry-all-errors https://api.github.com

git pull --quiet --ff-only
ACCESS_TOKEN=$(gh auth token) /usr/bin/python3 update_stats.py
if git diff --quiet -- dark_mode.svg light_mode.svg; then
  echo "no changes"
  exit 0
fi

# Separate identity so automated commits do not count as contributions.
git -c user.name="profile-card-bot" -c user.email="profile-card-bot@localhost" \
  commit --quiet -m "chore: update stats" -- dark_mode.svg light_mode.svg
git -c credential.helper= -c credential.helper='!gh auth git-credential' push --quiet
echo "pushed $(git rev-parse --short HEAD)"
