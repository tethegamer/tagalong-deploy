#!/usr/bin/env bash
# Pulls the private TagAlong app with a read-only deploy key (DEPLOY_KEY env var on Render), then installs it.
set -euo pipefail
umask 077
printf '%s\n' "$DEPLOY_KEY" > /tmp/deploy_key
rm -rf app
GIT_SSH_COMMAND="ssh -i /tmp/deploy_key -o StrictHostKeyChecking=accept-new" git clone --depth 1 -b "${APP_BRANCH:-main}" git@github.com:tethegamer/tagalong.git app
rm -f /tmp/deploy_key
git -C app rev-parse HEAD > app/.build-sha
cd app && npm install --omit=dev
