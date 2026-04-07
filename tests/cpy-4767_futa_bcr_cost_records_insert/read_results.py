#!/usr/bin/env python
"""Quick script to read Robot Framework test results"""
import xml.etree.ElementTree as ET
import os
import sys

# Accept results file as command-line argument
if len(sys.argv) > 1:
    results_file = sys.argv[1]
else:
    results_file = 'results/output.xml'

if not os.path.exists(results_file):
    print(f"❌ No results file found: {results_file}")
    print("Tests may still be running or haven't been executed yet.")
    print("\nUsage: python read_results.py [path/to/output.xml]")
    sys.exit(1)

try:
    tree = ET.parse(results_file)
    root = tree.getroot()

    # Get overall statistics
    stats = root.find('.//statistics/total/stat')
    if stats is not None:
        passed = stats.get('pass', '0')
        failed = stats.get('fail', '0')
        total = int(passed) + int(failed)
        print("=" * 60)
        print("ROBOT FRAMEWORK TEST RESULTS - TEST ENVIRONMENT")
        print("=" * 60)
        print(f"\nTotal Tests: {total}")
        print(f"Passed: {passed}")
        print(f"Failed: {failed}")

        if int(failed) == 0:
            print("\n✓ ALL TESTS PASSED!")
        else:
            print(f"\n✗ {failed} TEST(S) FAILED")

        # Get suite information
        suite = root.find('.//suite')
        if suite is not None:
            suite_name = suite.get('name', 'Unknown')
            print(f"\nTest Suite: {suite_name}")

        # Find failed tests
        if int(failed) > 0:
            print("\n" + "=" * 60)
            print("FAILED TESTS:")
            print("=" * 60)
            for test in root.findall('.//test'):
                status = test.find('status')
                if status is not None and status.get('status') == 'FAIL':
                    test_name = test.get('name', 'Unknown')
                    message = status.text if status.text else 'No error message'
                    print(f"\n✗ {test_name}")
                    print(f"  Error: {message[:200]}")

        # Show some passed tests as well
        print("\n" + "=" * 60)
        print("SAMPLE PASSED TESTS (first 10):")
        print("=" * 60)
        count = 0
        for test in root.findall('.//test'):
            status = test.find('status')
            if status is not None and status.get('status') == 'PASS':
                test_name = test.get('name', 'Unknown')
                print(f"✓ {test_name}")
                count += 1
                if count >= 10:
                    break

        print("\n" + "=" * 60)
        print("For full details, see: results/log.html")
        print("=" * 60)
    else:
        print("Could not find statistics in results file")

except ET.ParseError as e:
    print(f"Error parsing results: {e}")
    print("Tests may still be running or results file is incomplete")
except Exception as e:
    print(f"Unexpected error: {e}")

