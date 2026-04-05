#!/usr/bin/env python3
import re

print("\n" + "="*60)
print("TEST EXECUTION RESULTS (Partial - Run Interrupted)")
print("="*60)

with open('output.xml', 'r', encoding='utf-8') as f:
    content = f.read()

# Find all test tags with their status
pattern = r'<test[^>]*name="([^"]+)"[^>]*>.*?<status status="(PASS|FAIL)"'
matches = re.findall(pattern, content, re.DOTALL)

passed = 0
failed = 0

print(f"\nCompleted Tests ({len(matches)}):")
print("-" * 60)

for test_name, status in matches:
    print(f"{status:6s} | {test_name}")
    if status == "PASS":
        passed += 1
    else:
        failed += 1

print("-" * 60)
print(f"\nSummary:")
print(f"  PASSED: {passed}")
print(f"  FAILED: {failed}")
print(f"  TOTAL COMPLETED: {len(matches)}")
print(f"\nNote: Test run was interrupted. Some tests may not have completed.")
print("="*60 + "\n")

