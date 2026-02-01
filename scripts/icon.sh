#!/bin/bash

# Function to find the icon path based on WM_CLASS
get_icon_path() {
    local THEME="Papirus"
    local ICON="${1,,}"
    for size in 24x24 32x32 scalable; do
        local path="/usr/share/icons/$THEME/$size/apps/$ICON.svg"
        [[ -f "$path" ]] && echo "$path" && return
    done
    echo "/usr/share/pixmaps/$ICON.svg"
}

# Function to generate the JSON array of windows
generate_json() {
    local active_node=$(bspc query -N -n .focused)

    # Query windows on the currently focused desktop
    bspc query -N -d focused -n .window | while read -r node; do
        class=$(xprop -id "$node" WM_CLASS | awk -F\" '{print $4}')
        icon=$(get_icon_path "$class")
        
        # Check if window is hidden (minimized)
        if bspc query -N -n "$node.hidden" > /dev/null; then
            hidden="true"
        else
            hidden="false"
        fi
        
        # Check if window is focused
        if [[ "$node" == "$active_node" ]]; then
            focused="true"
        else
            focused="false"
        fi
        
        printf '{"id": "%s", "icon": "%s", "hidden": %s, "focused": %s}\n' "$node" "$icon" "$hidden" "$focused"
    done | jq -s -c .
}

# 1. Run once at startup
generate_json

# 2. Listen for events. 'desktop_focus' is what detects workspace changes.
bspc subscribe node_add node_remove node_state node_focus desktop_focus | while read -r event; do
    generate_json
done