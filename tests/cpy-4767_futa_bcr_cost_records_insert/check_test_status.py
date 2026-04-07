#!/usr/bin/env python3
"""
Check CPY-4767 Test Results from TEST Environment
Quick results parser for ongoing test execution
"""

import os
import sys
from pathlib import Path
import re

def check_test_status():
    """Check if tests are complete and parse results"""
    
    results_dir = Path("test_results_TEST_env")
    report_file = results_dir / "report.html"
    
    print("\n" + "="*60)
    print("CPY-4767 TEST EXECUTION STATUS - TEST ENVIRONMENT")
    print("="*60 + "\n")
    
    if not results_dir.exists():
        print("⏳ Tests initializing - results folder not created yet")
        print("\nPlease wait...")
        return
    
    print("📁 Results folder: EXISTS ✅\n")
    
    # List files in results directory
    if results_dir.exists():
        files = list(results_dir.glob("*"))
        if files:
            print("Files generated:")
            for f in files:
                size_mb = f.stat().st_size / (1024 * 1024)
                print(f"  - {f.name}: {size_mb:.2f} MB")
            print()
    
    if not report_file.exists():
        print("⏳ Tests still running - report not generated yet")
        print("\nPlease wait for completion...")
        return
    
    print("✅ Tests completed! Parsing results...\n")
    
    # Parse report.html
    try:
        with open(report_file, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Look for stats in JSON format
        stats_match = re.search(r'"pass":(\d+),"fail":(\d+),"skip":(\d+)', content)
        
        if stats_match:
            passed = int(stats_match.group(1))
            failed = int(stats_match.group(2))
            skipped = int(stats_match.group(3))
            total = passed + failed + skipped
            
            print("="*60)
            print("TEST RESULTS SUMMARY")
            print("="*60)
            print(f"\nTotal Tests:   {total}")
            print(f"✅ Passed:     {passed}")
            print(f"❌ Failed:     {failed}")
            print(f"⏭️  Skipped:    {skipped}")
            
            if total > 0:
                pass_rate = (passed / total) * 100
                print(f"\n📊 Pass Rate:  {pass_rate:.1f}%")
            
            print("\n" + "="*60)
            
            if failed == 0:
                print("🎉 ALL TESTS PASSED!")
            else:
                print(f"⚠️  {failed} test(s) failed - review report for details")
            
            print("\n📄 Full Report: test_results_TEST_env/report.html")
            print("="*60 + "\n")
            
        else:
            print("⚠️  Could not parse test statistics from report")
            print("Please open report.html manually to view results")
            
    except Exception as e:
        print(f"❌ Error parsing results: {e}")
        print("\nPlease check test_results_TEST_env/report.html manually")

if __name__ == "__main__":
    check_test_status()

