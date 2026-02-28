#!/bin/bash
# PostToolUse hook: Enforce 300-line file size limit
# Adapted from JDE project for CAPSPay

INPUT=$(cat)

# Extract file_path from tool_input JSON
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
tool_input = data.get('tool_input', {})
path = tool_input.get('file_path', '') or tool_input.get('relative_path', '')
print(path)
" 2>/dev/null)

# If no file path found, nothing to check
if [ -z "$FILE_PATH" ]; then
    exit 0
fi

# Handle relative paths - prepend project root
if [[ "$FILE_PATH" != /* ]]; then
    FILE_PATH="/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/$FILE_PATH"
fi

# Only check files within our project
PROJECT_DIR="/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay"
case "$FILE_PATH" in
    "$PROJECT_DIR"/*) ;;
    *) exit 0 ;;
esac

# Skip if file doesn't exist
if [ ! -f "$FILE_PATH" ]; then
    exit 0
fi

# Count lines
LINE_COUNT=$(wc -l < "$FILE_PATH" | tr -d ' ')

if [ "$LINE_COUNT" -gt 300 ]; then
    echo "BLOCKED: File $FILE_PATH has $LINE_COUNT lines (limit: 300)."
    echo "STOP and propose a split plan before continuing."
    exit 2
fi

exit 0
