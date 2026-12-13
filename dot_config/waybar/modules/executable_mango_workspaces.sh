#!/usr/bin/env bash

# usage: mango_workspaces.sh <tag-index 1-based>
# watches mmsg tags (WAYBAR_OUTPUT_NAME or all-tags), resubscribes itself if mangowm restarts
# exits empty outside mangowm, waybar must keep restart-interval 0 for this long-running watcher

TAG_INDEX="${1:?usage: mango_workspaces.sh <tag-index>}"

empty_json='{"text": "", "class": ["empty"], "tooltip": ""}'

if [[ -z "$MANGO_INSTANCE_SIGNATURE" ]] || ! command -v mmsg >/dev/null 2>&1; then
    echo "$empty_json"
    exit 0
fi

if [[ -n "$WAYBAR_OUTPUT_NAME" ]]; then
    watch_cmd=("mmsg" "watch" "tags" "$WAYBAR_OUTPUT_NAME")
else
    watch_cmd=("mmsg" "watch" "all-tags")
fi

render() {
    jq -c --unbuffered --argjson idx "$TAG_INDEX" '
        ((.all_tags[0].tags // .tags // []) | map(select(.index == $idx)) | .[0]
          // {is_active: false, is_urgent: false, client_count: 0})
        | (if .is_urgent then "urgent"
           elif .is_active then "active"
           elif (.client_count // 0) > 0 then "occupied"
           else "empty"
           end) as $class
        | if $class == "empty"
          then {"text": "", "class": ["empty"], "tooltip": ""}
          else {"text": "\($idx)",
                "class": [$class],
                "tooltip": "Tag \($idx), \(.client_count // 0) client(s)"}
          end
    ' 2>/dev/null || echo "$empty_json"
}

while true; do
    "${watch_cmd[@]}" 2>/dev/null | render
    sleep 1
done
