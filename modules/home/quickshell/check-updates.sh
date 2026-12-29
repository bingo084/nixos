cd "$flakeDir"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

# Resolve fresh inputs against a missing reference lock, leaving the real lock alone.
nix flake metadata --refresh --reference-lock-file "$tmp/empty.lock" \
  --output-lock-file "$tmp/candidate.lock" --json . > /dev/null

packages() {
  nix eval --offline --no-update-lock-file --no-write-lock-file \
    --option allow-import-from-derivation false --reference-lock-file "$1" \
    --json ".#nixosConfigurations.$host.config" --apply "$inventory" |
    jq -e 'map(select(.version != "")) | unique | group_by(.name) |
      map({key: .[0].name, value: map(.version)}) | from_entries | select(length > 0)'
}

packages "$PWD/flake.lock" > "$tmp/current.json"
packages "$tmp/candidate.lock" > "$tmp/candidate.json"

jq -s --slurpfile current flake.lock --slurpfile candidate "$tmp/candidate.lock" '
  def revisions: .nodes | with_entries(select(.value.locked.rev)) | map_values(.locked.rev);
  .[0] as $old | .[1] as $new | {
    current: ($current[0] | revisions),
    candidate: ($candidate[0] | revisions),
    changes: (($old + $new) | keys | map(select($old[.] != $new[.]) |
      {name: ., old: ($old[.] // []), new: ($new[.] // [])}))
  }' "$tmp/current.json" "$tmp/candidate.json"
