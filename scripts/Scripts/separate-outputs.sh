#!/usr/bin/env bash
# Space all active outputs $gap px apart on the x axis, laptop panel
# first, so no two screens share an edge and the cursor can't cross.
# Re-applies on every output event (hotplug, reload, mode change).

gap=10000

# Pin every output at once: one left unpinned gets auto-placed next to
# the others. Prints nothing if all are already in place (no loops).
separate() {
	local cmd
	cmd=$(swaymsg -t get_outputs -r | jq -r --argjson gap "$gap" '
		[.[] | select(.active)]
		| sort_by(.name != "eDP-1", .name)
		| to_entries
		| select(any(.[]; .value.rect.x != .key * $gap
			or .value.rect.y != 0))
		| map("output \(.value.name) pos \(.key * $gap) 0")
		| join("; ")')
	[[ -n $cmd ]] && swaymsg "$cmd" >/dev/null
}

separate
swaymsg -t subscribe -m '["output"]' |
	while read -r _; do separate; done
