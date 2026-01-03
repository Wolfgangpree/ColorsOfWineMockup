#!/bin/bash
# Script to read all wine description texts and output them

BASE_DIR="/Users/pree/Desktop/10 Wein-Beschreibungen"

for wine_dir in "$BASE_DIR"/*/; do
    wine_name=$(basename "$wine_dir")
    echo "=== $wine_name ==="
    
    for txt_file in "$wine_dir"*.txt; do
        if [ -f "$txt_file" ]; then
            filename=$(basename "$txt_file")
            echo "--- $filename ---"
            cat "$txt_file"
            echo ""
        fi
    done
    echo ""
done
