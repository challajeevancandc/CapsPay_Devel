#!/usr/bin/env python3
"""Fix SQL queries in Robot Framework test file to use proper Catenate syntax."""

import re

def fix_robot_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Fix pattern: ${var}=    Set Variable\n    ...    SQL
    # Replace with: ${var}=    Catenate    SEPARATOR=${SPACE}\n    ...    SQL
    def replace_set_variable_multiline(match):
        var_assignment = match.group(1)
        first_line = match.group(2).lstrip()

        # Return Catenate version
        return f"{var_assignment}    Catenate    SEPARATOR=${{SPACE}}\n    ...    {first_line}"

    # Pattern: ${query}=    Set Variable\n    ...    (anything)
    pattern = r'(\$\{[^}]+\}=)\s+Set Variable\r?\n\s+\.\.\.    (.+)'
    content = re.sub(pattern, replace_set_variable_multiline, content)

    # Also fix any remaining $([Environment]::NewLine) artifacts
    content = content.replace('$([Environment]::NewLine)', '')

    # Fix continuation lines: ensure exactly 4 spaces after ...
    # Pattern: newline + spaces + ... + (0-3 spaces or 5+ spaces) + non-whitespace
    def fix_continuation_spacing(match):
        indent = match.group(1)
        text = match.group(2)
        return f"{indent}...    {text}"

    # Match lines that start with ... and don't have exactly 4 spaces after
    content = re.sub(r'(\r?\n\s+)\.\.\.\s{0,3}([^\s\r\n])', fix_continuation_spacing, content)
    content = re.sub(r'(\r?\n\s+)\.\.\.\s{5,}', r'\1...    ', content)

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

    print(f"Fixed {filepath}")

if __name__ == '__main__':
    fix_robot_file('futa_bcr_cost_records_tests.robot')

