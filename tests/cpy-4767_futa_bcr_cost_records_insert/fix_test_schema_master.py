#!/usr/bin/env python3
"""
CPY-4767: Master Schema Fix Script
Consolidates all schema fixes into one comprehensive script.

This script replaces:
- apply_schema_fixes.py
- advanced_schema_fixes.py
- fix_all_schema_issues.py
- fix_queries.py
- fix_structure.py
- fix_sp_tests.py
- simplify_sp_tests.py

Usage:
    python fix_test_schema_master.py [filepath]
    
    If no filepath provided, defaults to 'futa_bcr_cost_records_tests.robot'
"""

import re
import shutil
import sys
from pathlib import Path
from datetime import datetime


class SchemaFixer:
    """Master schema fixer with all consolidated fixes"""
    
    def __init__(self, filepath):
        self.filepath = filepath
        self.backup_path = None
        self.original_content = None
        self.content = None
        self.changes_applied = []
        
    def create_backup(self):
        """Create timestamped backup of the file"""
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
        self.backup_path = f"{self.filepath}.backup_{timestamp}"
        shutil.copy(self.filepath, self.backup_path)
        print(f"✅ Backup created: {self.backup_path}")
        
    def read_file(self):
        """Read the file content"""
        with open(self.filepath, 'r', encoding='utf-8') as f:
            self.original_content = f.read()
            self.content = self.original_content
        print(f"✅ File read: {len(self.content)} bytes")
        
    def write_file(self):
        """Write the fixed content back to file"""
        with open(self.filepath, 'w', encoding='utf-8') as f:
            f.write(self.content)
        print(f"✅ File written: {len(self.content)} bytes")
        
    def restore_from_backup(self):
        """Restore file from backup"""
        if self.backup_path and Path(self.backup_path).exists():
            shutil.copy(self.backup_path, self.filepath)
            print(f"⚠️  Restored from backup: {self.backup_path}")
            
    def log_change(self, description, count=1):
        """Log a change that was applied"""
        self.changes_applied.append((description, count))
        
    # =========================================================================
    # FIX GROUP 1: Column Name Fixes
    # =========================================================================
    
    def fix_column_names(self):
        """Fix all incorrect column names"""
        print("\n1. Fixing column names...")
        
        # Primary Key
        self.content = re.sub(r'\bCost_Id\b', 'Ps_Eor_Tax_Id', self.content)
        self.log_change("Fixed Cost_Id → Ps_Eor_Tax_Id")
        
        # Amount columns in Ps_Eor_Tax
        self.content = re.sub(r'\bCost_Calculated_On\b', 'Amount_Calculated_On', self.content)
        self.log_change("Fixed Cost_Calculated_On → Amount_Calculated_On")
        
        self.content = re.sub(r'\bTax_Amount\b', 'Amount', self.content)
        self.log_change("Fixed Tax_Amount → Amount")
        
        self.content = re.sub(r'\bTaxable_Gross\b', 'Taxable_Amount', self.content)
        self.log_change("Fixed Taxable_Gross → Taxable_Amount")
        
        # State columns
        self.content = re.sub(r'\bcost\.State_Code\b', 'cost.State', self.content)
        self.content = re.sub(r'\bc\.State_Code\b', 'c.State', self.content)
        self.content = re.sub(r'\bt1\.State_Code\b', 't1.State', self.content)
        self.content = re.sub(r'\bt2\.State_Code\b', 't2.State', self.content)
        self.log_change("Fixed State_Code → State")
        
        # Billing table columns
        self.content = re.sub(r'\bbtax\.State_Code\b', 'btax.Work_State', self.content)
        self.content = re.sub(r'\bb\.State_Code\b', 'b.Work_State', self.content)
        self.log_change("Fixed billing State_Code → Work_State")
        
        self.content = re.sub(r'\bSubject_Wages\b', 'Amount_Billed_On', self.content)
        self.log_change("Fixed Subject_Wages → Amount_Billed_On")
        
        self.content = re.sub(r'\bBilling_Id\b', 'Timecard_Billing_Tax_Id', self.content)
        self.log_change("Fixed Billing_Id → Timecard_Billing_Tax_Id")
        
    # =========================================================================
    # FIX GROUP 2: Remove Non-Existent Columns
    # =========================================================================
    
    def fix_nonexistent_columns(self):
        """Remove references to columns that don't exist"""
        print("\n2. Removing non-existent column references...")
        
        # Remove Billing_Record_Id (doesn't exist)
        self.content = re.sub(
            r"AND\s+c\.Billing_Record_Id\s+IS\s+NULL",
            "",
            self.content,
            flags=re.IGNORECASE
        )
        self.content = re.sub(
            r"WHERE\s+c\.Billing_Record_Id\s+IS\s+NULL",
            "WHERE 1=1",
            self.content,
            flags=re.IGNORECASE
        )
        self.log_change("Removed Billing_Record_Id references")
        
    # =========================================================================
    # FIX GROUP 3: Fix Table References
    # =========================================================================
    
    def fix_table_references(self):
        """Fix incorrect table names"""
        print("\n3. Fixing table references...")
        
        # Billing Pool table
        self.content = re.sub(
            r'CapsPay\.Billing_Pool\b',
            'CapsPay.Cl_Client_Billing_Pool',
            self.content
        )
        self.log_change("Fixed Billing_Pool → Cl_Client_Billing_Pool")
        
        # Employee table
        self.content = re.sub(
            r'CapsPay\.Employee\b',
            'CapsPay.Eo_Eor_Employee',
            self.content
        )
        self.log_change("Fixed Employee → Eo_Eor_Employee")
        
    # =========================================================================
    # FIX GROUP 4: Fix Column References That Need JOINs
    # =========================================================================
    
    def fix_join_dependent_columns(self):
        """Fix columns that require proper JOINs"""
        print("\n4. Fixing JOIN-dependent column references...")
        
        # Employee_Id must come from Ps_Pay_Sheet
        self.content = re.sub(r'\bcost\.Employee_Id\b', 'ps.Eor_Employee_Id', self.content)
        self.content = re.sub(r'\bc\.Employee_Id\b', 'ps.Eor_Employee_Id', self.content)
        self.log_change("Fixed Employee_Id references to use ps.Eor_Employee_Id")
        
        # Eor_Id must come from Pr_Invoice_Group
        self.content = re.sub(r'\bcost\.Eor_Id\b', 'ig.Eor_Id', self.content)
        self.content = re.sub(r'\bps1\.Eor_Id\b', 'ig.Eor_Id', self.content)
        self.log_change("Fixed Eor_Id references to use ig.Eor_Id")
        
    # =========================================================================
    # FIX GROUP 5: Fix Date Columns
    # =========================================================================
    
    def fix_date_columns(self):
        """Fix Invoice_Date references"""
        print("\n5. Fixing date column references...")
        
        # Invoice_Date doesn't exist in cost table - use Pay_Year_Month
        self.content = re.sub(
            r'cost\.Invoice_Date\b',
            "CAST(CAST(cost.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)",
            self.content
        )
        self.content = re.sub(
            r'c\.Invoice_Date\b',
            "CAST(CAST(c.Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)",
            self.content
        )
        self.log_change("Fixed Invoice_Date references")
        
    # =========================================================================
    # FIX GROUP 6: Robot Framework Syntax
    # =========================================================================
    
    def fix_robot_syntax(self):
        """Fix Robot Framework syntax issues"""
        print("\n6. Fixing Robot Framework syntax...")
        
        # Fix continuation line spacing (ensure exactly 4 spaces after ...)
        def fix_continuation_spacing(match):
            indent = match.group(1)
            text = match.group(2)
            return f"{indent}...    {text}"
        
        # Match lines with ... followed by wrong spacing
        self.content = re.sub(
            r'(\r?\n\s+)\.\.\.\s{0,3}([^\s\r\n])',
            fix_continuation_spacing,
            self.content
        )
        self.content = re.sub(r'(\r?\n\s+)\.\.\.\s{5,}', r'\1...    ', self.content)
        self.log_change("Fixed Robot Framework continuation spacing")
        
    # =========================================================================
    # Main Execution
    # =========================================================================
    
    def apply_all_fixes(self):
        """Apply all fixes in order"""
        print("\n" + "="*70)
        print("MASTER SCHEMA FIXER - Applying All Fixes")
        print("="*70)
        
        original_size = len(self.content)
        
        self.fix_column_names()
        self.fix_nonexistent_columns()
        self.fix_table_references()
        self.fix_join_dependent_columns()
        self.fix_date_columns()
        self.fix_robot_syntax()
        
        new_size = len(self.content)
        
        print(f"\n{'='*70}")
        print(f"Content size: {original_size} → {new_size} bytes")
        print(f"Change: {new_size - original_size:+d} bytes")
        print(f"{'='*70}")
        
    def validate_fixes(self):
        """Validate that common issues are fixed"""
        print("\n7. Validating fixes...")
        
        issues = []
        
        # Check for remaining issues
        problematic_patterns = {
            'Cost_Id': 'Old primary key name still present',
            'Billing_Record_Id': 'Non-existent column still referenced',
            'Cost_Calculated_On': 'Old column name still present',
            'State_Code': 'Old state column name (check context)',
        }
        
        for pattern, description in problematic_patterns.items():
            if pattern in self.content:
                # Special handling for State_Code (OK in some contexts)
                if pattern == 'State_Code':
                    # Check if it's in a problematic context
                    if re.search(r'(cost|c|btax|b)\.State_Code', self.content):
                        issues.append(f"⚠️  {description}")
                else:
                    issues.append(f"⚠️  {description}")
        
        if issues:
            print("\nPotential remaining issues:")
            for issue in issues:
                print(f"  {issue}")
        else:
            print("✅ All common issues appear to be fixed!")
            
    def print_summary(self):
        """Print summary of changes"""
        print("\n" + "="*70)
        print("SUMMARY OF CHANGES APPLIED")
        print("="*70)
        for description, count in self.changes_applied:
            print(f"  ✓ {description}")
        print("="*70)


def main():
    """Main execution"""
    print("="*70)
    print("CPY-4767 Master Schema Fixer")
    print("Consolidates all schema fix scripts")
    print("="*70)
    print()
    
    # Get filepath from arguments
    if len(sys.argv) > 1:
        filepath = sys.argv[1]
    else:
        filepath = 'futa_bcr_cost_records_tests.robot'
    
    # Verify file exists
    if not Path(filepath).exists():
        print(f"❌ Error: File not found: {filepath}")
        print("\nUsage: python fix_test_schema_master.py [filepath]")
        return 1
    
    try:
        # Create fixer instance
        fixer = SchemaFixer(filepath)
        
        # Create backup
        fixer.create_backup()
        
        # Read file
        fixer.read_file()
        
        # Apply all fixes
        fixer.apply_all_fixes()
        
        # Validate
        fixer.validate_fixes()
        
        # Write file
        fixer.write_file()
        
        # Print summary
        fixer.print_summary()
        
        print("\n" + "="*70)
        print("✅ ALL FIXES APPLIED SUCCESSFULLY!")
        print("="*70)
        print(f"\nBackup saved: {fixer.backup_path}")
        print(f"\nNext steps:")
        print(f"1. Review the changes in {filepath}")
        print(f"2. Run tests: robot --outputdir results {filepath}")
        print(f"3. If issues occur, restore from: {fixer.backup_path}")
        print()
        
        return 0
        
    except PermissionError:
        print(f"❌ Error: Permission denied accessing {filepath}")
        return 1
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()
        
        # Try to restore from backup
        try:
            if hasattr(fixer, 'backup_path') and fixer.backup_path:
                fixer.restore_from_backup()
        except:
            pass
            
        return 1


if __name__ == '__main__':
    sys.exit(main())

