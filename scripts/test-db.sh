#!/usr/bin/env bash
# Teste les migrations et les règles sur le projet Supabase relié, dans une
# transaction annulée à la fin : rien ne reste dans la base.
#   bash scripts/test-db.sh            → migrations pas encore envoyées + tests
#   bash scripts/test-db.sh --tests    → tests seuls (migrations déjà envoyées)
set -euo pipefail
cd "$(dirname "$0")/.."

bundle="$(mktemp)"
trap 'rm -f "$bundle"' EXIT
{
  echo "begin;"
  if [[ "${1:-}" != "--tests" ]]; then
    for f in supabase/migrations/*.sql; do cat "$f"; echo; done
  fi
  cat supabase/tests/*.sql
  echo "rollback;"
} > "$bundle"

npx.cmd supabase db query --remote --yes -f "$bundle"
