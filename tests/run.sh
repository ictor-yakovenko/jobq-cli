#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export JOBQ_HOME="$tmp/queue"

fail() { printf 'not ok: %s\n' "$1" >&2; exit 1; }
pass() { printf 'ok: %s\n' "$1"; }

"$root/bin/jobq" init >/dev/null
[ -d "$JOBQ_HOME/pending" ] || fail init
pass init

id=$("$root/bin/jobq" add backup "nightly")
[ -f "$JOBQ_HOME/pending/$id" ] || fail add
grep -q '^payload=nightly$' "$JOBQ_HOME/pending/$id" || fail payload
pass add

claimed=$("$root/bin/jobq" claim w1)
[ -f "$JOBQ_HOME/claimed/$claimed" ] || fail claim
[ ! -f "$JOBQ_HOME/pending/$id" ] || fail moved
pass claim

"$root/bin/jobq" done "$claimed"
[ -f "$JOBQ_HOME/done/$claimed" ] || fail done
[ ! -f "$JOBQ_HOME/claimed/$claimed" ] || fail done-move
pass done

if "$root/bin/jobq" claim w2 >/dev/null 2>&1; then
  fail empty
fi
pass empty

counts=$("$root/bin/jobq" list)
printf '%s\n' "$counts" | grep -q '^done 1$' || fail list
pass list

if "$root/bin/jobq" add 'bad name' >/dev/null 2>&1; then
  fail bad-name
fi
pass bad-name
