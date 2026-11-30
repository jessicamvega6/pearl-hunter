#!/usr/bin/env bash
# PreToolUse hook (Bash): if a command would switch branches while the
# working tree has uncommitted or untracked changes, stop and make the
# session check in with the user before it runs.
#
# Several Claude sessions can share one checkout. Switching branches there
# carries (or clashes with) another session's half-finished work, so this
# forces a confirmation prompt instead of letting it happen silently.

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[ -z "$cmd" ] && exit 0

# Split compound commands into segments and look for a branch switch.
# A switch is `git switch ...` or `git checkout ...` without a ` -- `
# pathspec (`git checkout -- file` / `git checkout ref -- file` only
# restore files and are left alone).
switch_dir=""
found=0
while IFS= read -r seg; do
  seg="${seg#"${seg%%[![:space:]]*}"}"
  # Track a leading `cd <dir>` so the dirty check runs where the command does.
  if [[ $seg =~ ^cd[[:space:]]+([^[:space:]]+) ]]; then
    switch_dir="${BASH_REMATCH[1]}"
    continue
  fi
  read -r -a words <<<"$seg"
  i=0
  # Skip env assignments / wrappers before `git` (e.g. FOO=1 git ...).
  while [ $i -lt ${#words[@]} ] && [ "${words[$i]}" != "git" ]; do i=$((i + 1)); done
  [ $i -ge ${#words[@]} ] && continue
  i=$((i + 1))
  git_dir=""
  # Skip git's global options to reach the subcommand.
  while [ $i -lt ${#words[@]} ]; do
    w="${words[$i]}"
    case "$w" in
      -C) git_dir="${words[$((i + 1))]}"; i=$((i + 2)) ;;
      -c|--git-dir|--work-tree|--namespace) i=$((i + 2)) ;;
      -*) i=$((i + 1)) ;;
      *) break ;;
    esac
  done
  sub="${words[$i]}"
  case "$sub" in
    switch) ;;
    checkout) [[ " $seg " == *" -- "* ]] && continue ;;
    *) continue ;;
  esac
  [ -n "$git_dir" ] && switch_dir="$git_dir"
  found=1
  break
done < <(awk '{ gsub(/&&|\|\||;|\|/, "\n"); print }' <<<"$cmd")

[ "$found" -eq 0 ] && exit 0

dir="${cwd:-$PWD}"
if [ -n "$switch_dir" ]; then
  switch_dir="${switch_dir/#\~/$HOME}"
  case "$switch_dir" in
    /*) dir="$switch_dir" ;;
    *)  dir="$dir/$switch_dir" ;;
  esac
fi

changes=$(git -C "$dir" status --porcelain 2>/dev/null) || exit 0
[ -z "$changes" ] && exit 0

branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
count=$(wc -l <<<"$changes" | tr -d ' ')
preview=$(head -n 10 <<<"$changes")

reason="Branch switch blocked pending check-in: '$branch' has $count uncommitted/untracked change(s) in $dir, which may belong to another session:
$preview
Ask the user before switching. Commit or set the work aside (WIP commit, or a tagged stash - never bare 'git stash') only if they agree."

jq -n --arg r "$reason" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "ask",
    permissionDecisionReason: $r
  }
}'
