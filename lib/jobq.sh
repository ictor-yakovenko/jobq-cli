# shellcheck shell=bash

jobq_home() {
  printf '%s\n' "${JOBQ_HOME:-$PWD/.jobq}"
}

jobq_init() {
  local home=$1
  local dir
  for dir in pending claimed done; do
    mkdir -p -- "$home/$dir"
  done
}

jobq_valid_id() {
  case "$1" in
    ''|*[!A-Za-z0-9._-]*) return 1 ;;
    *) return 0 ;;
  esac
}

jobq_add() {
  local home=$1
  local name=$2
  local payload=${3:-}
  jobq_valid_id "$name" || { printf 'bad job name\n' >&2; return 2; }
  local dir="$home/pending"
  mkdir -p -- "$dir"
  local id
  id="job.$(date +%s).$$.$RANDOM"
  {
    printf 'name=%s\n' "$name"
    printf 'payload=%s\n' "$payload"
    printf 'added=%s\n' "$(date +%s)"
  } > "$dir/$id"
  printf '%s\n' "$id"
}

jobq_claim() {
  local home=$1
  local worker=${2:-worker}
  jobq_valid_id "$worker" || { printf 'bad worker\n' >&2; return 2; }
  local pending="$home/pending"
  local claimed="$home/claimed"
  mkdir -p -- "$pending" "$claimed"
  local src
  src=$(find "$pending" -maxdepth 1 -type f -name 'job.*' | sort | head -n 1)
  [ -n "$src" ] || return 1
  local base
  base=${src##*/}
  local dest="$claimed/${worker}--${base}"
  if mv -- "$src" "$dest" 2>/dev/null; then
    printf '%s\n' "${dest##*/}"
    return 0
  fi
  return 1
}

jobq_done() {
  local home=$1
  local claimed_name=$2
  jobq_valid_id "$claimed_name" || { printf 'bad claimed id\n' >&2; return 2; }
  local src="$home/claimed/$claimed_name"
  local dest="$home/done/$claimed_name"
  [ -f "$src" ] || return 1
  mkdir -p -- "$home/done"
  mv -- "$src" "$dest"
}

jobq_list() {
  local home=$1
  local p c d
  p=$(find "$home/pending" -maxdepth 1 -type f -name 'job.*' 2>/dev/null | wc -l | tr -d ' ')
  c=$(find "$home/claimed" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
  d=$(find "$home/done" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
  printf 'pending %s\nclaimed %s\ndone %s\n' "$p" "$c" "$d"
  local f
  find "$home/pending" -maxdepth 1 -type f -name 'job.*' 2>/dev/null | sort | while IFS= read -r f; do
    printf 'pending %s\n' "${f##*/}"
  done
}
