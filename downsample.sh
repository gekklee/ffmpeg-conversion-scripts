#!/bin/bash

src_dir="."
out_dir="converted"

find "$src_dir" -type f -iname "*.flac" | while read -r f; do
    # Extract bit depth and sample rate
    info=$(ffprobe -v error -select_streams a:0 \
        -show_entries stream=sample_rate,bits_per_raw_sample \
        -of default=noprint_wrappers=1:nokey=1 "$f")

    rate=$(echo "$info" | sed -n 1p)
    bits=$(echo "$info" | sed -n 2p)

    # Path inside the converted/ folder
    rel_path="${f#$src_dir/}"
    out_path="$out_dir/$rel_path"
    mkdir -p "$(dirname "$out_path")"

if [ "$rate" = "44100" ] && [ "$bits" = "16" ]; then
    echo "Skipping $rel_path (already correct)"
else
    echo "Converting $rel_path → 16-bit/44.1kHz"
    ffmpeg -i "$f" -sample_fmt s16 -ar 44100 -c:a flac "$out_path"
fi

done
