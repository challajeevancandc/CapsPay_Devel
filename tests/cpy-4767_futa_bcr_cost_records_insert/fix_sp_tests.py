#!/usr/bin/env python3
"""
Fix all SP execution test queries
"""

import re

def fix_sp_tests(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    print("Fixing SP execution tests...")

    # Fix the Tax_Type query - remove State_Code filter and fix syntax
    # Pattern: SELECT Tax_Type_Id FROM ... WHERE Tax_Type LIKE '%Supplemental BCR%' AND State/State_Code = 'CA' AND Is_Deleted = 0

    # Fix: Remove the State/State_Code filter completely
    content = re.sub(
        r"(SELECT Tax_Type_Id FROM CapsPay\.Pr_Tax_Type\s+WHERE Tax_Type_Id IN \(SELECT Tax_Type_Id FROM CapsPay\.Pr_Tax_Type WHERE Tax_Type LIKE '%Supplemental BCR%')(?: AND (?:State|State_Code) = '[A-Z]+')?(?: AND Is_Deleted = 0)",
        r"\1 AND Is_Deleted = 0)",
        content
    )

    # Also fix standalone queries
    content = re.sub(
        r"(SELECT Tax_Type_Id FROM CapsPay\.Pr_Tax_Type\s+WHERE Tax_Type LIKE '%Supplemental BCR%')(?: AND (?:State|State_Code) = '[A-Z]+')?(?: AND Is_Deleted = 0)",
        r"\1 AND Is_Deleted = 0",
        content
    )

    # Fix any remaining unclosed parentheses in Tax_Type queries
    content = re.sub(
        r'(Tax_Type LIKE \'%Supplemental BCR%\' AND Is_Deleted = 0)(?!\))',
        r'\1)',
        content
    )

    print("Fixed Tax_Type queries")

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

    print("✅ SP test fixes applied!")
    return True

if __name__ == '__main__':
    fix_sp_tests('futa_bcr_cost_records_tests.robot')
    print("\n" + "="*60)
    print("SP TEST FIXES COMPLETE")
    print("="*60)

