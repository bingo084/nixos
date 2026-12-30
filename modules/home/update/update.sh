if (( $# )) || [[ ! -t 0 || ! -t 1 ]]; then
  echo "Run update without arguments in an interactive terminal to review changes before switching." >&2
  exit 2
fi

cd "$flakeDir"
exec 9< .
flock -n 9 || { echo 'Another update is already running. Skipped commit and push.' >&2; exit 1; }

base=$(git rev-parse HEAD)
before=$(git status --porcelain)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

# Match the Git flake's working tree, including edits to tracked files.
mkdir "$tmp/flake"
git ls-files -z | while IFS= read -r -d '' file; do
  if [[ -e $file || -L $file ]]; then
    cp -a --parents -- "$file" "$tmp/flake"
  fi
done
candidate="$tmp/flake/flake.lock"
cp "$candidate" "$tmp/original"

# Filter only the expected lock header. Keep nh attached to the terminal.
show_input_changes() {
  while IFS= read -r line; do
    if [[ $line != "warning: updating lock file \"$candidate\":" ]]; then
      printf '%s\n' "$line" >&2
    fi
  done
}

echo 'Updating flake inputs…'
if ! nix flake update --flake "$tmp/flake" 2>&1 | show_input_changes; then
  echo 'Failed to update flake inputs. Kept the original flake.lock and skipped commit and push.' >&2
  exit 1
fi

if ! nh os build --no-update-lock-file --diff never --out-link "$tmp/result" "$tmp/flake"; then
  echo 'Build failed. Kept the original flake.lock and skipped commit and push.' >&2
  exit 1
fi

current=$(realpath /run/current-system)
result=$(realpath -e "$tmp/result")
if ! dix diff --output json "$current" "$result" > "$tmp/diff.json"; then
  echo 'Failed to compare systems. Skipped switch, commit and push.' >&2
  exit 1
fi

notify-send -a NixOS '系统构建完成' '请回到终端查看差异，确认是否切换。' ||
  echo 'Could not send a desktop notification. Review the changes here.' >&2

python3 -I "$preview" "$tmp/diff.json" || {
  status=$?
  if (( status == 10 )); then
    echo 'Canceled. Skipped switch, commit and push.'
    exit 0
  fi
  echo 'Preview failed. Skipped switch, commit and push.' >&2
  exit "$status"
}

if [[ $(realpath /run/current-system) != "$current" ]]; then
  echo 'The active system changed during review. Skipped switch, commit and push.' >&2
  exit 1
fi
if ! nh os switch --diff never "$result" || [[ $(realpath /run/current-system) != "$result" ]]; then
  echo 'Could not verify the switch. Kept the original flake.lock and skipped commit and push.' >&2
  exit 1
fi

echo 'System switched successfully.'

skip_commit() {
  echo "Skipped commit and push. $1"
  exit 0
}

if cmp -s "$candidate" "$tmp/original"; then
  skip_commit 'flake.lock is unchanged.'
fi
if ! cmp -s flake.lock "$tmp/original" || [[ $(git rev-parse HEAD) != "$base" ]]; then
  trap - EXIT
  echo "HEAD or flake.lock changed during the update. Left the working tree untouched and skipped commit and push. Candidate saved at $candidate" >&2
  exit 1
fi
cp "$candidate" flake.lock

[[ -z $before ]] || skip_commit 'The working tree already had local changes. Kept the updated flake.lock.'
[[ $(git branch --show-current) == main ]] || skip_commit 'The current branch is not main.'
[[ $(git status --porcelain) == ' M flake.lock' ]] || skip_commit 'Other files changed during the update.'

if ! git commit --only -m 'chore: update flake inputs' -- flake.lock; then
  echo 'Failed to commit flake.lock. Skipped push.' >&2
  exit 1
fi
commit=$(git rev-parse HEAD)
echo "Committed flake.lock (${commit:0:8})."

if ! git fetch --quiet origin refs/heads/main; then
  echo 'Could not fetch origin/main. Skipped push and kept the commit locally.' >&2
  exit 1
fi
if [[ $(git rev-parse FETCH_HEAD) != "$base" || $(git rev-parse "$commit^") != "$base" ]]; then
  echo 'Skipped push. Local history differs from origin/main. Run git status to review.'
  exit 0
fi
if ! git push --no-follow-tags origin "$commit:refs/heads/main"; then
  echo 'Push failed. Kept the commit locally.' >&2
  exit 1
fi
echo 'Pushed to origin/main.'
