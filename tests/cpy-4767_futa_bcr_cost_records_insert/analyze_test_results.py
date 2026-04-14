#!/usr/bin/env python
"""
Comprehensive Test Failure Analyzer
Parses Robot Framework output.xml and identifies issues for remediation
"""

import xml.etree.ElementTree as ET
import sys
from pathlib import Path
from datetime import datetime

def parse_test_failures(xml_file):
    """Parse output.xml and extract detailed failure information"""
    
    if not Path(xml_file).exists():
        print(f"ERROR: File not found: {xml_file}")
        return None
    
    try:
        tree = ET.parse(xml_file)
        root = tree.getroot()
        
        # Collect statistics
        stats = {
            'total': 0,
            'passed': 0,
            'failed': 0,
            'skipped': 0
        }
        
        # Find statistics
        stat_elem = root.find('.//statistics/total/stat')
        if stat_elem is not None:
            stats['passed'] = int(stat_elem.get('pass', 0))
            stats['failed'] = int(stat_elem.get('fail', 0))
            stats['total'] = stats['passed'] + stats['failed']
        
        # Collect failures with details
        failures = []
        for test in root.findall('.//test'):
            status = test.find('status')
            if status is not None and status.get('status') == 'FAIL':
                test_name = test.get('name', 'Unknown')
                error_msg = status.text or 'No error message'
                
                # Extract tags
                tags = []
                for tag in test.findall('.//tag'):
                    if tag.text and tag.text != 'skip':
                        tags.append(tag.text)
                
                # Extract documentation
                doc = test.find('doc')
                test_doc = doc.text if doc is not None and doc.text else ''
                
                failures.append({
                    'name': test_name,
                    'error': error_msg,
                    'tags': tags,
                    'doc': test_doc
                })
        
        return {
            'stats': stats,
            'failures': failures
        }
        
    except ET.ParseError as e:
        print(f"XML still being written (tests running): {e}")
        return None
    except Exception as e:
        print(f"ERROR: {e}")
        return None

def categorize_failures(failures):
    """Categorize failures by type for easier remediation"""
    
    categories = {
        'database': [],
        'cap_violations': [],
        'eor_rules': [],
        'chronological': [],
        'data_quality': [],
        'other': []
    }
    
    for failure in failures:
        name = failure['name'].lower()
        error = failure['error'].lower()
        
        if 'database' in name or 'connection' in name:
            categories['database'].append(failure)
        elif 'cap' in name or 'exceeds' in error or 'wage' in error:
            categories['cap_violations'].append(failure)
        elif 'eor' in name or 'caps' in name or 'pai' in name:
            categories['eor_rules'].append(failure)
        elif 'chronological' in name or 'order' in name:
            categories['chronological'].append(failure)
        elif 'zero' in name or 'negative' in name or 'validation' in name:
            categories['data_quality'].append(failure)
        else:
            categories['other'].append(failure)
    
    return categories

def generate_failure_report(results):
    """Generate comprehensive failure report"""
    
    if not results:
        return
    
    stats = results['stats']
    failures = results['failures']
    
    print("\n" + "="*70)
    print("TEST EXECUTION SUMMARY")
    print("="*70 + "\n")
    print(f"Total Tests:  {stats['total']}")
    print(f"Passed:       {stats['passed']} ({stats['passed']/stats['total']*100 if stats['total'] > 0 else 0:.1f}%)")
    print(f"Failed:       {stats['failed']} ({stats['failed']/stats['total']*100 if stats['total'] > 0 else 0:.1f}%)")
    print(f"\n" + "="*70 + "\n")
    
    if not failures:
        print("ALL TESTS PASSED! No failures to remediate.\n")
        return
    
    print(f"FAILED TESTS: {len(failures)} failures require attention\n")
    print("="*70 + "\n")
    
    # Categorize failures
    categories = categorize_failures(failures)
    
    # Report by category
    for cat_name, cat_failures in categories.items():
        if cat_failures:
            print(f"\n[{cat_name.upper().replace('_', ' ')}] - {len(cat_failures)} failures")
            print("-" * 70)
            
            for i, failure in enumerate(cat_failures, 1):
                print(f"\n{i}. {failure['name']}")
                if failure['doc']:
                    doc_short = failure['doc'][:100] + "..." if len(failure['doc']) > 100 else failure['doc']
                    print(f"   Doc: {doc_short}")
                
                # Truncate error message for readability
                error = failure['error']
                if len(error) > 300:
                    error = error[:300] + "...(truncated)"
                print(f"   Error: {error}")
    
    print("\n" + "="*70)
    print("REMEDIATION RECOMMENDATIONS")
    print("="*70 + "\n")
    
    if categories['database']:
        print("DATABASE FAILURES:")
        print("   - Check VPN connection")
        print("   - Verify database server is accessible")
        print("   - Ensure proper credentials\n")
    
    if categories['cap_violations']:
        print("CAP VIOLATION FAILURES:")
        print("   - Review stored procedure capping logic")
        print("   - Verify per-state cap calculation")
        print("   - Check PARTITION BY clause includes STATE dimension\n")
    
    if categories['eor_rules']:
        print("EOR RULE FAILURES:")
        print("   - Verify PAI resident state logic")
        print("   - Check CAPS work state logic")
        print("   - Review IIF expressions in stored procedure\n")
    
    if categories['chronological']:
        print("CHRONOLOGICAL PROCESSING FAILURES:")
        print("   - Verify ORDER BY clause matches specification")
        print("   - Check Created_On timestamp usage")
        print("   - Review ROW_NUMBER() logic\n")
    
    if categories['data_quality']:
        print("DATA QUALITY FAILURES:")
        print("   - Review test data setup")
        print("   - Check for NULL values")
        print("   - Verify data integrity\n")
    
    print("\n" + "="*70 + "\n")
    
    # Save failures to file for further analysis
    output_file = Path(xml_file).parent / "failure_analysis.txt"
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(f"Test Failure Analysis\n")
        f.write(f"Generated: {datetime.now()}\n\n")
        f.write(f"Total: {stats['total']}, Passed: {stats['passed']}, Failed: {stats['failed']}\n\n")
        
        for failure in failures:
            f.write(f"\nTest: {failure['name']}\n")
            f.write(f"Tags: {', '.join(failure['tags'])}\n")
            f.write(f"Error:\n{failure['error']}\n")
            f.write("-" * 70 + "\n")
    
    print(f"Detailed analysis saved to: {output_file}\n")

if __name__ == "__main__":
    xml_file = sys.argv[1] if len(sys.argv) > 1 else "results_pai_2026_dev/output.xml"
    
    print(f"\nAnalyzing: {xml_file}")
    print(f"Time: {datetime.now().strftime('%H:%M:%S')}\n")
    
    results = parse_test_failures(xml_file)
    
    if results:
        generate_failure_report(results)
    else:
        print("Could not analyze results (tests may still be running)\n")


