#!/usr/bin/env bash
set -euo pipefail

# Scan all tracked files under projects/
git ls-files -z projects/ | while IFS= read -r -d '' file; do
    slash_count=$(printf '%s' "$file" | tr -cd '/' | wc -c | tr -d ' ')
    dir=$(dirname "$file")
    filename=$(basename "$file")

    # Preserve original extension safely
    if [[ "$filename" == *.* ]]; then
        ext_suffix=".${filename##*.}"
    else
        ext_suffix=""
    fi

    new_slug=""

    # 3-tier: projects/tier1/tier2/file.ext
    if [ "$slash_count" -eq 3 ]; then
        tier1=$(printf '%s' "$file" | cut -d'/' -f2)
        tier2=$(printf '%s' "$file" | cut -d'/' -f3)
        new_slug="${tier1}-${tier2}"

    # 4-tier: projects/tier1/tier2/tier3/file.ext
    elif [ "$slash_count" -eq 4 ]; then
        tier1=$(printf '%s' "$file" | cut -d'/' -f2)
        tier2=$(printf '%s' "$file" | cut -d'/' -f3)
        tier3=$(printf '%s' "$file" | cut -d'/' -f4)
        new_slug="${tier1}-${tier2}-${tier3}"
    fi

    if [ -n "$new_slug" ]; then
        new_filename=$(printf '%s%s' "$new_slug" "$ext_suffix" | tr '[:upper:]' '[:lower:]')
        final_path="$dir/$new_filename"

        if [ "$file" != "$final_path" ]; then
            echo "Renaming (${slash_count}-slash depth): '$file' -> '$final_path'"
            git mv "$file" "$final_path"
        fi
    fi
done
