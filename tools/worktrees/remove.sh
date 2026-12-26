#!/bin/sh
# Removes a git worktree of this repository, and the Bazel output base that belongs to it.
#
#   tools/worktrees/remove.sh <worktree>                      remove the worktree and its output base
#   tools/worktrees/remove.sh --output-base-only <worktree>   only the output base: the worktree stays
#
# Bazel keeps one output base for each workspace path, outside the worktree, and nothing else deletes
# it when the worktree goes (docs/build.md, Sharing build outputs between checkouts). In order:
#
#   1. `bazel info output_base` in the worktree. It comes first because it starts a server when none
#      runs, and the next step stops that server again.
#   2. `bazel --noblock_for_lock shutdown`: a server that is still building refuses, and then nothing is
#      removed and the script exits 3.
#   3. `git worktree remove --force` and `git worktree prune`, from the main worktree. The caller has
#      checked before that nothing tracked is dirty and nothing is unpushed; --force is for the
#      untracked build artifacts only.
#   4. The output base is renamed, made writable and deleted. Only when its DO_NOT_BUILD_HERE names this
#      worktree and its name is the 32 hex digits Bazel gives it: so never the shared disk cache, the
#      repository cache, or the output base of another checkout. When the check fails, the output base
#      stays and the script says so; the worktree is removed all the same.
#
# The command for Bazel is $BAZEL, `bazel` by default. Exit codes: 0 done, 2 usage, 3 a Bazel command
# still runs in the worktree, 4 not a linked worktree of a git repository.
set -eu

die() {
  code=$1
  shift
  echo "remove.sh: $*" >&2
  exit "$code"
}

only_base=false
if [ "${1-}" = --output-base-only ]; then
  only_base=true
  shift
fi
[ $# -eq 1 ] || die 2 "usage: remove.sh [--output-base-only] <worktree>"
worktree=$(cd "$1" 2>/dev/null && pwd -P) || die 4 "no directory $1"
bazel=${BAZEL:-bazel}

resolved() {
  (cd "$1" 2>/dev/null && pwd -P) || echo "$1"
}

# The first worktree git lists is the main one. Paths are compared resolved: git may list /tmp for /private/tmp.
listed=$(git -C "$worktree" worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p') || listed=""
[ -n "$listed" ] || die 4 "$worktree is not in a git repository"
main=$(resolved "$(echo "$listed" | sed -n 1p)")
[ "$main" != "$worktree" ] || die 4 "$worktree is the main worktree, which is never removed"
linked=$(echo "$listed" | sed 1d | while IFS= read -r path; do
  [ "$(resolved "$path")" != "$worktree" ] || echo yes
done)
[ -n "$linked" ] || die 4 "$worktree is not a worktree of $main"

base=""
if [ -f "$worktree/MODULE.bazel" ]; then
  base=$(cd "$worktree" && "$bazel" info output_base 2>/dev/null) || base=""
fi
if [ -n "$base" ]; then
  (cd "$worktree" && "$bazel" --noblock_for_lock shutdown >/dev/null 2>&1) ||
    die 3 "a Bazel command still runs in $worktree: nothing removed"
fi

# Whether the output base is this worktree's, decided while the worktree is there to resolve its path.
if [ -n "$base" ]; then
  owner=$(cat "$base/DO_NOT_BUILD_HERE" 2>/dev/null) || owner=""
  name=$(basename "$base")
  case "$name" in
    *[!0-9a-f]*) name="" ;;
  esac
  if [ -z "$owner" ] || [ "$(resolved "$owner")" != "$worktree" ] || [ ${#name} -ne 32 ]; then
    echo "remove.sh: keeping $base: it does not look like the output base of $worktree" >&2
    base=""
  fi
fi

if ! $only_base; then
  git -C "$main" worktree remove --force "$worktree"
  git -C "$main" worktree prune
  echo "removed the worktree $worktree"
fi

[ -n "$base" ] || exit 0
doomed="$base.removing.$$"
mv "$base" "$doomed"
chmod -R u+w "$doomed" 2>/dev/null || true
rm -rf "$doomed"
echo "removed the output base $base"
