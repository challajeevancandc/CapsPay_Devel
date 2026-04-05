#!/usr/bin/env python3
"""
Comprehensive fix script for all remaining test issues
"""

import re

def fix_all_remaining_issues(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    print("Applying all fixes...")

    # Find where Keywords section ends and Test Cases section starts
    keywords_end = None
    test_cases_start = None

    for i, line in enumerate(lines):
        if line.strip() == '*** Test Cases ***':
            test_cases_start = i
        if keywords_end is None and test_cases_start is not None:
            break
        if '*** Keywords ***' in line:
            # Find the last keyword before Test Cases
            for j in range(i+1, len(lines)):
                if lines[j].strip() == '*** Test Cases ***':
                    keywords_end = j - 1
                    # Find last non-empty line before Test Cases
                    while keywords_end > i and lines[keywords_end].strip() == '':
                        keywords_end -= 1
                    break

    print(f"Keywords end at line {keywords_end}, Test Cases start at line {test_cases_start}")

    # Find the 5 helper keywords to move
    helpers_to_move = []
    helper_names = [
        'Verify Scenario 1 Cost Values',
        'Verify Capped Employee Cost Records',
        'Verify Capping Scenario Records',
        'Verify Billing Pool Behavior',
        'Verify Jane Doe Scenario'
    ]

    i = 0
    while i < len(lines):
        line = lines[i].strip()
        if line in helper_names:
            # Found a helper keyword - extract it
            start = i
            i += 1
            # Find the end of this keyword (next keyword/test or end of file)
            while i < len(lines):
                next_line = lines[i].strip()
                # Stop if we hit another keyword/test (starts at column 0, not indented)
                if next_line and not lines[i].startswith((' ', '\t')) and next_line != '':
                    break
                i += 1

            # Extract the keyword
            helper_lines = lines[start:i]
            helpers_to_move.append((start, i, helper_lines))
            print(f"Found {line} at lines {start}-{i}")
        else:
            i += 1

    # Remove helpers from their current location (in reverse order to maintain indices)
    for start, end, _ in reversed(helpers_to_move):
        del lines[start:end]
        print(f"Removed helper from lines {start}-{end}")

    # Re-find Test Cases start after deletions
    test_cases_start = None
    for i, line in enumerate(lines):
        if line.strip() == '*** Test Cases ***':
            test_cases_start = i
            break

    # Insert helpers before Test Cases section
    insert_pos = test_cases_start
    for _, _, helper_lines in helpers_to_move:
        lines[insert_pos:insert_pos] = helper_lines + ['\n']
        insert_pos += len(helper_lines) + 1

    print(f"Inserted {len(helpers_to_move)} helper keywords before Test Cases")

    # Join lines back to content
    content = ''.join(lines)

    # Fix the duplicate TC025 - rename second one to TC029
    content = content.replace(
        'TC025_Billing_Cost_Tax_Amount_Comparison',
        'TC029_Billing_Cost_Tax_Amount_Comparison',
        1  # Only replace first occurrence
    )
    print("Renamed duplicate TC025 to TC029")

    # Fix queries that reference non-existent tables/columns
    # Fix Verify Billing Pool Behavior query
    content = re.sub(
        r'(Verify Billing Pool Behavior.*?WHERE c\.Billing_Pool_Id)',
        lambda m: m.group(1).replace('b.Employee_Id', 'ps.Eor_Employee_Id').replace('b.Subject_Wages', 'b.Amount_Billed_On'),
        content,
        flags=re.DOTALL
    )

    # Write back
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

    print("✅ All structural fixes applied!")
    return True

if __name__ == '__main__':
    fix_all_remaining_issues('futa_bcr_cost_records_tests.robot')
    print("\n" + "="*60)
    print("STRUCTURAL FIXES COMPLETE")
    print("="*60)

