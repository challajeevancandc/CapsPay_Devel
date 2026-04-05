#!/usr/bin/env python3
"""
Simplify SP execution tests to use hardcoded Tax_Type_Id
"""

import re

def fix_sp_hardcode_tax_type(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    print("Simplifying SP execution tests...")

    # Pattern to find and replace the Tax_Type query section
    # Replace:
    #   ${query_tax_type}=    Catenate...
    #   ...query...
    #   @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    #   ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}
    # With:
    #   ${tax_type_id}=    Set Variable    13341  # FUTA BCR Supplemental tax type

    pattern = r'# Get Tax Type ID for CA Supplemental BCR\s+\${query_tax_type}=.*?Set Variable\s+\${tax_type_result\[0\]\[0\]}'
    replacement = '# Use FUTA BCR Supplemental tax type ID\n    ${tax_type_id}=    Set Variable    13341'

    content = re.sub(pattern, replacement, content, flags=re.DOTALL)

    print("Simplified Tax_Type_Id retrieval")

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

    print("✅ SP test simplifications applied!")
    return True

if __name__ == '__main__':
    fix_sp_hardcode_tax_type('futa_bcr_cost_records_tests.robot')
    print("\n" + "="*60)
    print("SP TEST SIMPLIFICATION COMPLETE")
    print("="*60)

