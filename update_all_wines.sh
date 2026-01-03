#!/bin/bash
# Script to read all wine texts and create a summary

BASE="/Users/pree/Desktop/10 Wein-Beschreibungen"

echo "Reading all wine descriptions..."
echo ""

# Function to extract URL from text
extract_url() {
    grep -oE 'https?://[^[:space:]]+' "$1" | head -1
}

# Function to extract text without URL
extract_text() {
    grep -vE '^https?://' "$1" | sed '/^$/d' | head -100
}

for wine_dir in "$BASE"/*/; do
    wine_name=$(basename "$wine_dir")
    echo "Processing: $wine_name"
    
    count=0
    for txt_file in "$wine_dir"*.txt "$wine_dir"*.TXT 2>/dev/null; do
        if [ -f "$txt_file" ]; then
            count=$((count + 1))
        fi
    done
    echo "  Found $count description files"
    echo ""
done
