#
#!/bin/bash

get_icon_path() {
    local THEME="Papirus"
    local ICON="${1,,}"
    for size in 24x24 32x32 scalable; do
        local path="/usr/share/icons/$THEME/$size/apps/$ICON.svg"
        [[ -f "$path" ]] && echo "$path" && return
    done
    echo "/usr/share/pixmaps/$ICON.svg"
}

generate_json() {
    # Get the ID of the currently focused window
    local active_node=$(bspc query -N -n .focused)

    bspc query -N -d focused -n .window | while read -r node; do
        class=$(xprop -id "$node" WM_CLASS | awk -F\" '{print $4}')
        icon=$(get_icon_path "$class")
        
        # Check hidden
        bspc query -N -n "$node.hidden" > /dev/null && hidden="true" || hidden="false"
        
        # Check focused
        [[ "$node" == "$active_node" ]] && focused="true" || focused="false"
        
        printf '{"id": "%s", "icon": "%s", "hidden": %s, "focused": %s}\n' "$node" "$icon" "$hidden" "$focused"
    done | jq -s -c .
}

generate_json

bspc subscribe node_add node_remove node_state node_focus desktop_focus | while read -r event; do
    generate_json
done
