#!/usr/bin/env bash
# Teste sur le projet Supabase relié, dans une transaction annulée à la fin
# (rien ne reste dans la base) : les migrations pas encore installées, puis
# les tests de supabase/tests/.
#   bash scripts/test-db.sh
set -euo pipefail
cd "$(dirname "$0")/.."

# Versions déjà installées sur le projet.
# (requête passée par fichier : npx.cmd, sous Git Bash, casse les guillemets)
query="$(mktemp)"
echo "select coalesce(string_agg(version, chr(32)), chr(45)) as v from supabase_migrations.schema_migrations" > "$query"
installed="$(npx.cmd supabase db query --remote --read-only -f "$query" 2>/dev/null \
  | grep -o "\"v\": *\"[^\"]*\"" | sed "s/.*: *\"\\([^\"]*\\)\"/\\1/" || true)"
rm -f "$query"

bundle="$(mktemp)"
trap 'rm -f "$bundle"' EXIT
{
  echo "begin;"
  for f in supabase/migrations/*.sql; do
    version="$(basename "$f" | cut -d_ -f1)"
    if [[ " $installed " != *" $version "* ]]; then
      echo "-- migration en attente : $f" >&2
      cat "$f"; echo
    fi
  done
  cat supabase/tests/*.sql
  echo "rollback;"
} > "$bundle"

npx.cmd supabase db query --remote --yes -f "$bundle" | grep -o '"resultat": "[^"]*"\|"message":"[^}]*'
