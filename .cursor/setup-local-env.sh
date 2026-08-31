#!/usr/bin/env bash
# Idempotent local-dev reconcile for AgentGPT.
#
# Safe to run repeatedly and on every boot. It:
#   1. creates a development .env if one does not exist,
#   2. points the Prisma datasource at SQLite (the repo defaults to MySQL),
#   3. generates the Prisma client and syncs the local SQLite database.
#
# Heavy dependency installation lives in install.sh; this script only performs
# fast, repository-state reconciliation that must be correct on every checkout.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "[env-setup] Creating .env for local development"
  # Default to mock mode when no OpenAI key is present so the agent loop works
  # offline; use the real OpenAI service automatically when a key is provided.
  if [ -n "${OPENAI_API_KEY:-}" ]; then default_mock=false; else default_mock=true; fi
  {
    echo "NODE_ENV=development"
    echo "NEXTAUTH_SECRET=$(openssl rand -base64 32)"
    echo "NEXTAUTH_URL=http://localhost:3000"
    echo "DATABASE_URL=file:./db.sqlite"
    echo "OPENAI_API_KEY=${OPENAI_API_KEY:-}"
    echo "NEXT_PUBLIC_FF_MOCK_MODE_ENABLED=${NEXT_PUBLIC_FF_MOCK_MODE_ENABLED:-$default_mock}"
  } > .env
fi

# The committed schema targets MySQL; convert it to SQLite for local dev. This
# mirrors ./prisma/useSqlite.sh from the README and is a no-op once converted.
if grep -q 'provider *= *"mysql"' prisma/schema.prisma; then
  echo "[env-setup] Switching Prisma datasource to SQLite for local dev"
  ./prisma/useSqlite.sh
fi
# useSqlite.sh runs `sed -ie`, which leaves a schema.prismae backup behind.
rm -f prisma/schema.prismae

echo "[env-setup] Generating Prisma client and syncing SQLite database"
npx prisma generate
npx prisma db push --skip-generate
