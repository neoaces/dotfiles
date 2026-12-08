#!/usr/bin/env bash
# Git merge driver for pi/settings.json: changelog versions take the max;
# other keys merge 3-way at top level, failing on a real conflict.
# Usage: merge-settings.sh %O %A %B  (result written to %A)
set -euo pipefail
base="$1" ours="$2" theirs="$3"

out="$(jq -n --slurpfile o "$base" --slurpfile a "$ours" --slurpfile b "$theirs" '
  def ver: split(".") | map(tonumber? // 0);
  def maxv(x; y): if x == null then y elif y == null then x
                  elif (x | ver) >= (y | ver) then x else y end;
  def strip: del(.lastChangelogVersion, .extensionChangelogVersions);
  ($o[0] // {}) as $O | $a[0] as $A | $b[0] as $B |
  (reduce ($A, $B, $O | strip | keys_unsorted[]) as $k ([];
     if any(.[]; . == $k) then . else . + [$k] end)) as $keys |
  (reduce $keys[] as $k ({};
     if   ($A | has($k)) == ($B | has($k)) and $A[$k] == $B[$k] then (if $A | has($k) then .[$k] = $A[$k] else . end)
     elif ($B | has($k)) == ($O | has($k)) and $B[$k] == $O[$k] then (if $A | has($k) then .[$k] = $A[$k] else . end)
     elif ($A | has($k)) == ($O | has($k)) and $A[$k] == $O[$k] then (if $B | has($k) then .[$k] = $B[$k] else . end)
     else error("conflict on \($k)") end)) as $rest |
  ([$A, $B | .extensionChangelogVersions // {} | keys[]] | unique) as $ek |
  $rest
  | .lastChangelogVersion = maxv($A.lastChangelogVersion; $B.lastChangelogVersion)
  | .extensionChangelogVersions = (reduce $ek[] as $k ({};
      .[$k] = maxv($A.extensionChangelogVersions[$k]; $B.extensionChangelogVersions[$k])))
  | with_entries(select(.value != null))
')" || exit 1

printf '%s\n' "$out" > "$ours"
