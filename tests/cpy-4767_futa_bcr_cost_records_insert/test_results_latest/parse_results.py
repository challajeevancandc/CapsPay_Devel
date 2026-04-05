#!/usr/bin/env python3
import xml.etree.ElementTree as ET

tree = ET.parse('output.xml')
root = tree.getroot()

# Get overall statistics
stats = root.find('.//statistics/total/stat')
if stats is not None:
    passed = stats.get('pass', '0')
    failed = stats.get('fail', '0')
    skip = stats.get('skip', '0')
    print(f"\n{'='*60}")
    print(f"TEST EXECUTION SUMMARY")
    print(f"{'='*60}")
    print(f"PASSED: {passed}")
    print(f"FAILED: {failed}")
    print(f"SKIPPED: {skip}")
    print(f"TOTAL: {int(passed) + int(failed) + int(skip)}")
    print(f"{'='*60}\n")

# Get individual test results
suite = root.find('.//suite')
if suite is not None:
    print("Individual Test Results:")
    print("-" * 60)
    for test in suite.findall('.//test'):
        name = test.get('name', 'Unknown')
        status = test.find('status')
        if status is not None:
            result = status.get('status', 'UNKNOWN')
            print(f"{result:6s} | {name}")
    print("-" * 60)

