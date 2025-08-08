#!/bin/bash

src_dir="."
out_dir="converted"

find "$src_dir" -type f -iname "*.flac" -print0 | while IFS= read -r -d '' f; do
    # Get sample rate and bit depth
    info=$(ffprobe -v error -select_streams a:0 \
        -show_entries stream=sample_rate,bits_per_raw_sample \
        -of default=noprint_wrappers=1:nokey=1 "$f")

    rate=$(echo "$info" | sed -n 1p)
    bits=$(echo "$info" | sed -n 2p)

    # Get relative path from src_dir
    rel_path="${f#$src_dir/}"

    # Sanitize filename (replace colon and slash with underscore)
    dir_part=$(dirname "$rel_path")
    file_part=$(basename "$rel_path" | sed 's/[:\/]/_/g')
    out_path="$out_dir/$dir_part/$file_part"

    mkdir -p "$(dirname "$out_path")"

    if [ "$rate" = "44100" ] && [ "$bits" = "16" ]; then
        echo "Skipping: $rel_path (already 16/44.1)"
    else
        echo "Converting: $rel_path → $out_path"
        ffmpeg -v quiet -y -i "$f" -sample_fmt s16 -ar 44100 \
            -c:a flac "$out_path"
    fi
done
