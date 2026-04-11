"""
Fix all incorrect indices and variable names in the test file
"""
import re

file_path = r"d:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot"

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Track changes
changes = []

# Fix 1: Replace ${record[17]} with ${record[16]} (Work_State)
count = content.count('${record[17]}')
if count > 0:
    content = content.replace('${record[17]}', '${record[16]}')
    changes.append(f"Fixed {count} occurrences of record[17] -> record[16]")

# Fix 2: Replace ${record[18]} with ${record[3]} (Amount_Calculated_On)
count = content.count('${record[18]}')
if count > 0:
    content = content.replace('${record[18]}', '${record[3]}')
    changes.append(f"Fixed {count} occurrences of record[18] -> record[3]")

# Fix 3: Replace ${record[20]} with ${record[15]} (Created_On)
count = content.count('${record[20]}')
if count > 0:
    content = content.replace('${record[20]}', '${record[15]}')
    changes.append(f"Fixed {count} occurrences of record[20] -> record[15]")

# Fix 4: Replace ${record[12]} with ${record[10]} for eor_id assignments ONLY
pattern = r'\$\{eor_id\}\s*=\s*Set Variable\s+\$\{record\[12\]\}'
replacement = r'${eor_id}=    Set Variable    ${record[10]}'
count = len(re.findall(pattern, content))
if count > 0:
    content = re.sub(pattern, replacement, content)
    changes.append(f"Fixed {count} eor_id assignments record[12] -> record[10]")

# Fix 5: Replace ${record[9]} with ${record[8]} for employee_id assignments ONLY
pattern = r'\$\{employee_id\}\s*=\s*Set Variable\s+\$\{record\[9\]\}'
replacement = r'${employee_id}=    Set Variable    ${record[8]}'
count = len(re.findall(pattern, content))
if count > 0:
    content = re.sub(pattern, replacement, content)
    changes.append(f"Fixed {count} employee_id assignments record[9] -> record[8]")

# Fix 6: Replace billing_tax_id with cost_id variable names
count = content.count('${billing_tax_id}')
if count > 0:
    # First replace the assignment
    content = re.sub(
        r'\$\{billing_tax_id\}\s*=\s*Set Variable\s+\$\{record\[16\]\}',
        '${cost_id}=    Set Variable    ${record[0]}',
        content
    )
    # Then replace all usages
    content = content.replace('${billing_tax_id}', '${cost_id}')
    # Fix any comments
    content = content.replace('billing_tax_id is not None', 'cost_id is not None')
    content = content.replace('billing record (billing_tax_id', 'cost record (cost_id')
    changes.append(f"Replaced billing_tax_id with cost_id")

# Fix 7: Replace amount_billed_on with amount_calculated_on
pattern = r'\$\{amount_billed_on\}\s*=\s*Set Variable\s+\$\{record\[3\]\}'
count = len(re.findall(pattern, content))
if count > 0:
    content = re.sub(pattern, '${amount_calculated_on}=    Set Variable    ${record[3]}', content)
    content = content.replace('${amount_billed_on}', '${amount_calculated_on}')
    content = content.replace('Amount ${amount_calculated_on}', 'Amount ${amount_calculated_on}')
    changes.append(f"Replaced amount_billed_on with amount_calculated_on")

# Fix 8: Replace bill_created_on with created_on
count = content.count('${bill_created_on}')
if count > 0:
    content = content.replace('${bill_created_on}', '${created_on}')
    changes.append(f"Replaced bill_created_on with created_on")

# Fix 9: Update log messages from Billing to Cost
content = re.sub(r'Log\s+Billing \$\{cost_id\}', r'Log    Cost ${cost_id}', content)

# Fix 10: Fix pay_date assignments that use wrong index
content = re.sub(
    r'\$\{pay_date\}\s*=\s*Set Variable\s+\$\{record\[15\]\}',
    '${pay_date}=    Set Variable    ${record[12]}',
    content
)

# Fix 11: Fix pay_year assignments from [10] to [9]
pattern = r'\$\{pay_year\}\s*=\s*Set Variable\s+\$\{record\[10\]\}'
count = len(re.findall(pattern, content))
if count > 0:
    content = re.sub(pattern, '${pay_year}=    Set Variable    ${record[9]}', content)
    changes.append(f"Fixed {count} pay_year assignments record[10] -> record[9]")

# Save the file
with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ File fixed successfully!")
print(f"\nChanges made:")
for change in changes:
    print(f"  - {change}")

