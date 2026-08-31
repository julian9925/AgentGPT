#!/usr/bin/env bash
# One-time dependency install for AgentGPT.
#
# With environment builds this runs once to produce the baseline snapshot; the
# per-boot reconcile (env file, SQLite datasource, DB sync) lives in
# setup-local-env.sh, which is also run here so just-in-time setups are fully
# usable without a build.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
cd "$here/.."

npm ci
bash "$here/setup-local-env.sh"
