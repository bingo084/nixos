cacheDir=${XDG_CACHE_HOME:-"$HOME/.cache"}/check-updates
cache="$cacheDir/$host.json"
mkdir -p "$cacheDir"
tmp=$(mktemp -d "$cacheDir/.check.XXXXXXXX")

read_cache() {
  jq -e --arg key "${1:-}" '
    select($key == "" or .key == $key) | .result |
    select(.checkedAt and .current and .candidate and (.changes | type == "array")) |
    .stale = ($key == "")
  ' "$cache"
}

finish() {
  local status=$?
  rm -rf -- "$tmp"
  if (( status != 0 )) && [[ -f $cache ]]; then
    read_cache && exit 0
  fi
  exit "$status"
}
trap finish EXIT

cd "$flakeDir"
# Nix can return success after falling back to stale upstream metadata.
status=0
nix flake metadata --refresh --reference-lock-file "$tmp/empty.lock" \
  --output-lock-file "$tmp/candidate.lock" --json . > "$tmp/meta" 2> "$tmp/log" || status=$?
cat "$tmp/log" >&2
if (( status != 0 )) || [[ $(<"$tmp/log") == *"using cached version"* ]]; then
  exit 1
fi

# The Git flake snapshot includes flake.lock and tracked working-tree edits.
sourceHash=$(jq -er .locked.narHash "$tmp/meta")
key=$({ printf '%s\n' "$sourceHash" "$0"; cat "$tmp/candidate.lock"; } | sha256sum)

packages() {
  nix eval --offline --no-update-lock-file --no-write-lock-file \
    --option allow-import-from-derivation false --reference-lock-file "$1" \
    --json ".#nixosConfigurations.$host" --apply "$inventory" |
    jq -e '
      def url: first(flatten[] | strings | select(test("^https?://"))) // null;
      map(select(.version != "")) | group_by(.name) |
      map({key: .[0].name, value: {
        versions: (map(.version) | unique),
        changelog: (map(.changelog) | url),
        homepage: (map(.homepage) | url)
      }}) | from_entries | select(length > 0)'
}

if [[ ! -f $cache ]] || ! read_cache "$key" > "$tmp/result"; then
  packages "$PWD/flake.lock" > "$tmp/current.json" || exit 1
  packages "$tmp/candidate.lock" > "$tmp/candidate.json" || exit 1

  jq -s --slurpfile current "$PWD/flake.lock" --slurpfile candidate "$tmp/candidate.lock" '
    def revisions: .nodes | with_entries(select(.value.locked.rev)) | map_values(.locked.rev);
    .[0] as $old | .[1] as $new | {
      current: ($current[0] | revisions),
      candidate: ($candidate[0] | revisions),
      changes: (($old + $new) | to_entries | map(.key as $name |
        select($old[$name].versions != $new[$name].versions) |
        {name: $name, old: ($old[$name].versions // []), new: ($new[$name].versions // []),
         changelog: .value.changelog, homepage: .value.homepage}))
    }' "$tmp/current.json" "$tmp/candidate.json" > "$tmp/result"
  if [[ $(nix flake metadata --offline --json . | jq -er .locked.narHash) != "$sourceHash" ]]; then
    echo 'Local configuration changed during the update check.' >&2
    exit 1
  fi
fi

jq -e --arg key "$key" '{key: $key, result: (. + {checkedAt: (now | floor), stale: false})}' \
  "$tmp/result" > "$tmp/cache"
mv -f "$tmp/cache" "$cache"
jq '.result' "$cache"
