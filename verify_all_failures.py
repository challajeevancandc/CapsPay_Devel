#!/usr/bin/env python
"""
Comprehensive Test Failure Analysis
Extracts and categorizes all test failures from Robot Framework output.xml
"""
import xml.etree.ElementTree as ET
import sys
from collections import defaultdict

def analyze_all_failures(xml_file):
    try:
        tree = ET.parse(xml_file)
        root = tree.getroot()
        
        # Get statistics
        stats = root.find('.//statistics/total/stat')
        if stats is not None:
            total_pass = int(stats.get('pass', 0))
            total_fail = int(stats.get('fail', 0))
            total_skip = int(stats.get('skip', 0))
            total_tests = total_pass + total_fail + total_skip
            
            print("="*80)
            print("COMPREHENSIVE TEST FAILURE ANALYSIS")
            print("="*80)
            print(f"\nTest Execution Summary:")
            print(f"  Total Tests:  {total_tests}")
            print(f"  Passed:       {total_pass} ({100*total_pass/total_tests if total_tests > 0 else 0:.1f}%)")
            print(f"  Failed:       {total_fail} ({100*total_fail/total_tests if total_tests > 0 else 0:.1f}%)")
            print(f"  Skipped:      {total_skip} ({100*total_skip/total_tests if total_tests > 0 else 0:.1f}%)")
            print()
        
        # Find all failed tests and categorize them
        failed_tests = []
        error_categories = defaultdict(list)
        
        for test in root.findall('.//test'):
            test_name = test.get('name', 'Unknown')
            status = test.find('status')
            if status is not None and status.get('status') == 'FAIL':
                error_msg = status.text or "No error message"
                failed_tests.append((test_name, error_msg))
                
                # Categorize errors
                if 'Invalid column name' in error_msg:
                    if 'Eor_Tax_Id' in error_msg:
                        error_categories['Column: Eor_Tax_Id'].append(test_name)
                    elif 'Resident_State' in error_msg:
                        error_categories['Column: Resident_State'].append(test_name)
                    elif 'Billing_Pool' in error_msg:
                        error_categories['Column: Billing_Pool_Id/Name'].append(test_name)
                    else:
                        error_categories['Column: Other'].append(test_name)
                elif 'Incorrect syntax' in error_msg:
                    error_categories['SQL Syntax Error'].append(test_name)
                elif 'IndexError' in error_msg:
                    error_categories['Empty Result Set'].append(test_name)
                elif 'should not exceed' in error_msg or 'exceed' in error_msg.lower():
                    error_categories['Data Validation: Cap Exceeded'].append(test_name)
                elif 'missing' in error_msg.lower():
                    error_categories['Data Integrity: Missing Records'].append(test_name)
                elif 'Stored procedure' in error_msg and 'Took' in error_msg:
                    error_categories['Performance: Timeout'].append(test_name)
                elif 'should be >=' in error_msg or '!=' in error_msg:
                    error_categories['Data Validation: Value Mismatch'].append(test_name)
                else:
                    error_categories['Other'].append(test_name)
        
        # Print categorized failures
        if error_categories:
            print("="*80)
            print("FAILURE CATEGORIES")
            print("="*80)
            for category, tests in sorted(error_categories.items()):
                print(f"\n{category} ({len(tests)} tests):")
                for test in tests:
                    print(f"  • {test}")
        
        # Print detailed failures
        if failed_tests:
            print("\n" + "="*80)
            print("DETAILED FAILURE REPORT")
            print("="*80)
            
            for i, (name, msg) in enumerate(failed_tests, 1):
                print(f"\n{i}. {name}")
                print("-" * 80)
                
                # Truncate very long messages
                if len(msg) > 500:
                    print(f"Error: {msg[:500]}...")
                    print(f"\n[Message truncated - {len(msg)} total characters]")
                else:
                    print(f"Error: {msg}")
                
                # Extract specific error details
                if 'ProgrammingError' in msg:
                    print("\n⚠️  Type: Database/SQL Error")
                    if 'Invalid column name' in msg:
                        # Extract column names
                        import re
                        columns = re.findall(r"Invalid column name '(\w+)'", msg)
                        if columns:
                            print(f"Missing Columns: {', '.join(set(columns))}")
                elif 'IndexError' in msg:
                    print("\n⚠️  Type: Empty Result Set (Query returned no data)")
                elif '!=' in msg or 'should' in msg:
                    print("\n⚠️  Type: Assertion Failure (Test Validation Failed)")
        
        return len(failed_tests)
        
    except Exception as e:
        print(f"Error analyzing file: {e}")
        import traceback
        traceback.print_exc()
        return -1

if __name__ == '__main__':
    xml_file = sys.argv[1] if len(sys.argv) > 1 else 'results/output.xml'
    num_failures = analyze_all_failures(xml_file)
    
    print("\n" + "="*80)
    print("ANALYSIS COMPLETE")
    print("="*80)
    if num_failures > 0:
        print(f"Found {num_failures} failed tests requiring attention.")
    elif num_failures == 0:
        print("All tests passed! ✅")
    print("="*80 + "\n")
    
    sys.exit(0 if num_failures == 0 else 1)

