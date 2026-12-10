#!/usr/bin/env bash
# Pulls the private TagAlong app with a read-only deploy key (DEPLOY_KEY env var on Render), then installs it.
set -euo pipefail
umask 077
printf '%s\n' "$DEPLOY_KEY" > /tmp/deploy_key
rm -rf app
export GIT_SSH_COMMAND="ssh -i /tmp/deploy_key -o StrictHostKeyChecking=accept-new"
if [ -n "${APP_REF:-}" ]; then
  # Pin to an exact commit (APP_REF = full SHA) for reproducible deploys.
  mkdir app && git -C app init -q && git -C app remote add origin git@github.com:tethegamer/tagalong.git
  git -C app fetch -q --depth 1 origin "$APP_REF" && git -C app checkout -q FETCH_HEAD
else
  git clone -q --depth 1 -b "${APP_BRANCH:-main}" git@github.com:tethegamer/tagalong.git app
fi
rm -f /tmp/deploy_key
git -C app rev-parse HEAD > app/.build-sha
cd app && npm install --omit=dev
