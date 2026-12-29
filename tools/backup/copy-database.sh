#!/usr/bin/env bash
# Copies production's public schema into the backup project. Production is only read. Used by .github/workflows/db-backup.yml.
#
#   full   everything: drop and recreate the backup's public schema, then restore (always on Mondays IST, or FULL=1).
#   light  everything except the big content tables below, which are most of the bytes and rarely change. Used when the backup
#          already holds the same questions and lessons. It runs in one transaction, so a failure leaves the last good copy in
#          place, and the script then makes a full copy.
#
# Why: Supabase Free allows 5 GB of egress a month, and a full dump every day spends about 2 GB of it.
# Needs PRIMARY_DIRECT_URL, BACKUP_DIRECT_URL and STAMP. Writes heymey-$STAMP.dump in the current folder.
set -euo pipefail

# These tables point only at each other, so leaving them out never breaks a foreign key.
CONTENT=(Question QuestionVersion Lesson PaperSource PaperCandidate PaperFile PaperPageText PaperKeyEntry PaperUpload PaperQuestionDraft PaperDraftMeta PaperDraftCleanup)
DUMP="heymey-$STAMP.dump"

# One line that changes whenever a question or lesson is added, edited, published or taken down.
content_state() {
  psql "$1" -v ON_ERROR_STOP=1 -Atc "
    select (select count(*) || ':' || coalesce(sum(hashtext(\"id\"::text || \"status\" || \"currentVersion\" || coalesce(\"reviewNote\", ''))::bigint), 0) from public.\"Question\")
        || '|' || (select count(*) || ':' || coalesce(sum(hashtext(\"id\"::text || \"status\" || coalesce(\"reviewedBy\"::text, ''))::bigint), 0) from public.\"QuestionVersion\")
        || '|' || (select count(*) || ':' || coalesce(sum(hashtext(\"id\"::text || \"status\" || \"updatedAt\"::text)::bigint), 0) from public.\"Lesson\")"
}

table_list() {
  psql "$1" -v ON_ERROR_STOP=1 -Atc "select string_agg(table_name || '.' || column_name || ':' || udt_name, ',' order by table_name, column_name) from information_schema.columns where table_schema = 'public'"
}

full_copy() {
  echo "Full copy"
  rm -f "$DUMP"
  pg_dump "$PRIMARY_DIRECT_URL" --schema=public --no-owner --no-privileges -Fc -Z 9 -f "$DUMP"
  psql "$BACKUP_DIRECT_URL" -v ON_ERROR_STOP=1 -qc "drop schema if exists public cascade; create schema public;"
  # Newer pg_dump versions put CREATE SCHEMA public in the dump; we create it above, so leave that entry out.
  pg_restore -l "$DUMP" | grep -v -E "[0-9]+ SCHEMA - public | DEFAULT ACL " > restore.list || true
  pg_restore --no-owner --no-privileges --exit-on-error -L restore.list -d "$BACKUP_DIRECT_URL" "$DUMP"
}

# ALTER TABLE lines for every table in the backup that has its own triggers.
user_triggers() {
  psql "$BACKUP_DIRECT_URL" -v ON_ERROR_STOP=1 -Atc "select distinct format('alter table public.%I $1 trigger user;', c.relname) from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_namespace n on n.oid = c.relnamespace where not t.tgisinternal and n.nspname = 'public'"
}

light_copy() {
  echo "Light copy: questions, lessons and papers are unchanged in the backup project"
  local skip=() names="" t
  for t in "${CONTENT[@]}"; do
    skip+=("--exclude-table=public.\"$t\"")
    names+="'$t',"
  done
  pg_dump "$PRIMARY_DIRECT_URL" --schema=public --data-only --no-owner --no-privileges "${skip[@]}" -Fc -Z 9 -f "$DUMP" || return 1
  {
    echo "begin;"
    # Append-only tables (AuditLog) refuse TRUNCATE. Their triggers are paused in the BACKUP copy, inside this transaction only.
    user_triggers disable || return 1
    psql "$BACKUP_DIRECT_URL" -v ON_ERROR_STOP=1 -Atc "select 'truncate ' || string_agg(format('public.%I', tablename), ', ') || ';' from pg_tables where schemaname = 'public' and tablename not in (${names%,})" || return 1
    pg_restore --data-only --no-owner --no-privileges -f - "$DUMP" || return 1
    user_triggers enable || return 1
    echo "commit;"
  } > light.sql || return 1
  psql "$BACKUP_DIRECT_URL" -v ON_ERROR_STOP=1 -q -f light.sql > /dev/null || return 1
  rm -f light.sql
}

mode=full
if [ "${FULL:-0}" != 1 ] && [ "$(TZ=Asia/Kolkata date +%u)" != 1 ]; then
  if [ "$(table_list "$PRIMARY_DIRECT_URL")" = "$(table_list "$BACKUP_DIRECT_URL")" ] \
    && a=$(content_state "$PRIMARY_DIRECT_URL") && b=$(content_state "$BACKUP_DIRECT_URL" 2>/dev/null) && [ "$a" = "$b" ]; then
    mode=light
  fi
fi
if [ "$mode" = light ] && ! light_copy; then
  echo "::warning::The light copy failed and was rolled back. Making a full copy instead."
  mode=full
fi
if [ "$mode" = full ]; then full_copy; fi
echo "Copy: $mode, compressed dump $(($(stat -c %s "$DUMP") / 1024 / 1024)) MB"
