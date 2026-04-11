#!/usr/bin/env python
"""
Analyze test failures from Robot Framework output.xml
"""
import xml.etree.ElementTree as ET
import sys

def analyze_failures(xml_file):
    try:
        tree = ET.parse(xml_file)
        root = tree.getroot()
        
        # Get statistics
        stats = root.find('.//statistics/total/stat')
        if stats is not None:
            total_pass = int(stats.get('pass', 0))
            total_fail = int(stats.get('fail', 0))
            total_skip = int(stats.get('skip', 0))
            
            print(f"Test Statistics:")
            print(f"  Pass: {total_pass}")
            print(f"  Fail: {total_fail}")
            print(f"  Skip: {total_skip}")
            print()
        
        # Find failed tests
        failed_tests = []
        for test in root.findall('.//test'):
            test_name = test.get('name', 'Unknown')
            status = test.find('status')
            if status is not None and status.get('status') == 'FAIL':
                error_msg = status.text or "No error message"
                failed_tests.append((test_name, error_msg))
        
        if failed_tests:
            print(f"Found {len(failed_tests)} failed tests:")
            print("=" * 80)
            for i, (name, msg) in enumerate(failed_tests[:20], 1):
                print(f"\n{i}. {name}")
                print(f"   Error: {msg[:500]}")
                if len(msg) > 500:
                    print(f"   ... (truncated)")
            
            if len(failed_tests) > 20:
                print(f"\n... and {len(failed_tests) - 20} more failures")
        else:
            print("No failed tests found!")
        
        return len(failed_tests)
        
    except Exception as e:
        print(f"Error analyzing file: {e}")
        import traceback
        traceback.print_exc()
        return -1

if __name__ == '__main__':
    xml_file = sys.argv[1] if len(sys.argv) > 1 else 'results/output_CAPS_2026.xml'
    num_failures = analyze_failures(xml_file)
    sys.exit(0 if num_failures == 0 else 1)

