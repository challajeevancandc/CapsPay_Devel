#!/bin/bash
# PreToolUse hook for mcp__serena__write_memory
# Reminds Claude to ask before creating handover notes

# Check if the memory file name contains "handover"
if echo "$CLAUDE_TOOL_INPUT" | grep -qi "handover"; then
    echo "STOP! Did you ask the user first?"
    echo "Before creating handover notes, you MUST ask:"
    echo ""
    echo "  Would you like me to create session handover notes before we end?"
    echo "  This will help continue seamlessly in the next session."
    echo ""
    echo "If user has NOT confirmed, do NOT proceed with writing the memory."
fi
