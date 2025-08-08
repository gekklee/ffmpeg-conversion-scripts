#!/bin/bash

src_dir="converted"
out_dir="alac"

mkdir -p "$out_dir"

find "$src_dir" -type f -iname "*.flac" | while read -r f; do
    rel_path="${f#$src_dir/}"
    out_path="$out_dir/${rel_path%.flac}.m4a"

    mkdir -p "$(dirname "$out_path")"

    echo "Converting $rel_path → ALAC"
    ffmpeg -i "$f" -c:a alac "$out_path"
done
