"""Diagnostic: Per-employee tax breakdown — V03 sources vs T4 script sources."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import pyodbc
from config import DBConfig

EMP_ID = int(sys.argv[1]) if len(sys.argv) > 1 else 1997611
EOR_ID = int(sys.argv[2]) if len(sys.argv) > 2 else 1

RATE = 1.3978

Q_AUTO = """
SET NOCOUNT ON;
SELECT ptt.Tax_Type_Id, ptt.Description, ptt.Country, pet.State,
       SUM(pet.Amount) AS total_amt, COUNT(*) AS recs
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
JOIN CapsPay.Ps_Eor_Tax pet ON pet.Timecard_Header_Id = hed.Timecard_Header_Id
    AND pet.Is_Deleted = 0 AND pet.Is_Employee_Tax = 1
JOIN CapsPay.Pr_Tax_Type ptt ON ptt.Tax_Type_Id = pet.Tax_Type_Id
WHERE ps.Eor_Employee_Id = ? AND ps.Pay_Year = 2025 AND ps.Is_Deleted = 0
    AND ig.Eor_Id = ?
    AND (ptt.Country = 'CA' OR ptt.Tax_Type_Id = 9074)
GROUP BY ptt.Tax_Type_Id, ptt.Description, ptt.Country, pet.State
ORDER BY ptt.Tax_Type_Id
"""

Q_MANUAL_ALL = """
SET NOCOUNT ON;
SELECT pt.Tax_Type_Id, pt.Description, pt.State, dty.Deduction_Type,
       SUM(tcd.Amount) AS total_amt, COUNT(*) AS recs
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
JOIN CapsPay.Tc_Timecard_Deduction tcd ON tcd.Timecard_Header_Id = hed.Timecard_Header_Id
    AND tcd.Is_Deleted = 0
JOIN CapsPay.Pr_Deduction_Type dty ON dty.Deduction_Type_Id = tcd.Deduction_Type_Id
    AND dty.Is_Deleted = 0 AND dty.Deduction_Class_Id = 13
JOIN CapsPay.Pr_Tax_Type pt ON pt.Country = 'CA'
    AND pt.State = CASE WHEN dty.Deduction_Type = 'canada' THEN ''
                       ELSE REPLACE(dty.Deduction_Type, 'can-', '') END
WHERE ps.Eor_Employee_Id = ? AND ps.Pay_Year = 2025 AND ps.Is_Deleted = 0
    AND ig.Eor_Id = ?
GROUP BY pt.Tax_Type_Id, pt.Description, pt.State, dty.Deduction_Type
ORDER BY pt.Tax_Type_Id
"""

Q_MANUAL_NOT_EXISTS = """
SET NOCOUNT ON;
SELECT pt.Tax_Type_Id, pt.Description, pt.State,
       SUM(tcd.Amount) AS total_amt, COUNT(*) AS recs
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
JOIN CapsPay.Tc_Timecard_Header hed ON hed.Pay_Sheet_Id = ps.Pay_Sheet_Id AND hed.Is_Deleted = 0
JOIN CapsPay.Tc_Timecard_Deduction tcd ON tcd.Timecard_Header_Id = hed.Timecard_Header_Id
    AND tcd.Is_Deleted = 0
JOIN CapsPay.Pr_Deduction_Type dty ON dty.Deduction_Type_Id = tcd.Deduction_Type_Id
    AND dty.Is_Deleted = 0 AND dty.Deduction_Class_Id = 13
JOIN CapsPay.Pr_Tax_Type pt ON pt.Country = 'CA'
    AND pt.State = CASE WHEN dty.Deduction_Type = 'canada' THEN ''
                       ELSE REPLACE(dty.Deduction_Type, 'can-', '') END
WHERE ps.Eor_Employee_Id = ? AND ps.Pay_Year = 2025 AND ps.Is_Deleted = 0
    AND ig.Eor_Id = ?
    AND NOT EXISTS (
        SELECT 1 FROM CapsPay.Ps_Eor_Tax pet_chk
        JOIN CapsPay.Pr_Tax_Type ptt_chk ON ptt_chk.Tax_Type_Id = pet_chk.Tax_Type_Id
            AND ptt_chk.Country = 'CA'
        WHERE pet_chk.Timecard_Header_Id = hed.Timecard_Header_Id
            AND pet_chk.Is_Deleted = 0 AND pet_chk.Is_Employee_Tax = 1
    )
GROUP BY pt.Tax_Type_Id, pt.Description, pt.State
ORDER BY pt.Tax_Type_Id
"""

Q_SCRIPT_AUTO = """
SET NOCOUNT ON;
SELECT pt.Tax_Type_Id, pt.Description, SUM(tax.Amount) AS amt_usd
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted = 0
JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
WHERE ps.Pay_Year = 2025 AND ig.Eor_Id = ? AND emp.Employee_Type_Id != 2
    AND ig.Is_Sent_To_Accounting = 1 AND pt.Country = 'CA' AND empm.Last_Name != 'Test'
    AND ps.Eor_Employee_Id = ?
GROUP BY pt.Tax_Type_Id, pt.Description
ORDER BY pt.Tax_Type_Id
"""

Q_SCRIPT_MANUAL = """
SET NOCOUNT ON;
SELECT pt.Tax_Type_Id, pt.Description, SUM(tcd.Amount) AS amt_usd, dty.Deduction_Type
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
JOIN CapsPay.Tc_Timecard_Deduction tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
    AND tcd.Is_Deleted = 0
JOIN CapsPay.Pr_Deduction_Type dty ON dty.Deduction_Type_Id = tcd.Deduction_Type_Id
    AND dty.Is_Deleted = 0 AND dty.Deduction_Class_Id = 13
LEFT JOIN CapsPay.Pr_Tax_Type pt ON pt.Country = 'CA'
    AND pt.State = CASE WHEN dty.Deduction_Type = 'canada' THEN ''
                       ELSE REPLACE(dty.Deduction_Type, 'can-', '') END
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
WHERE ps.Pay_Year = 2025 AND ig.Eor_Id = ? AND emp.Employee_Type_Id != 2
    AND ig.Is_Sent_To_Accounting = 1 AND pt.Country = 'CA' AND empm.Last_Name != 'Test'
    AND ps.Is_Deleted = 0 AND dty.Deduction_Class_Id = 13
    AND ps.Eor_Employee_Id = ?
GROUP BY pt.Tax_Type_Id, pt.Description, dty.Deduction_Type
ORDER BY pt.Tax_Type_Id
"""


def main():
    conn = pyodbc.connect(DBConfig.from_env().connection_string)
    cur = conn.cursor()

    print("=" * 100)
    print(f"EMPLOYEE {EMP_ID} — EOR_ID={EOR_ID} — Tax Breakdown")
    print("=" * 100)

    # V03 AUTO
    print("\n--- V03 AUTO (Ps_Eor_Tax, Country=CA or TaxType=9074) ---")
    cur.execute(Q_AUTO, (EMP_ID, EOR_ID))
    auto_total = 0
    for r in cur.fetchall():
        amt = float(r[4])
        auto_total += amt
        print(f"  TaxType={r[0]:>6} ({r[1]:<35}) Country={r[2]} "
              f"State=[{r[3]}] USD=${amt:.2f} rows={r[5]}")
    print(f"  AUTO TOTAL USD: ${auto_total:.2f}")

    # V03 MANUAL (all)
    print("\n--- V03 MANUAL ALL (Tc_Timecard_Deduction, DeductionClass=13) ---")
    cur.execute(Q_MANUAL_ALL, (EMP_ID, EOR_ID))
    man_total = 0
    for r in cur.fetchall():
        amt = float(r[4])
        man_total += amt
        print(f"  TaxType={r[0]:>6} ({r[1]:<35}) State=[{r[2]}] "
              f"DedType={r[3]} USD=${amt:.2f} rows={r[5]}")
    print(f"  MANUAL ALL TOTAL USD: ${man_total:.2f}")

    # V03 MANUAL (with NOT EXISTS)
    print("\n--- V03 MANUAL with NOT EXISTS (current fix) ---")
    cur.execute(Q_MANUAL_NOT_EXISTS, (EMP_ID, EOR_ID))
    manx_total = 0
    for r in cur.fetchall():
        amt = float(r[3])
        manx_total += amt
        print(f"  TaxType={r[0]:>6} ({r[1]:<35}) State=[{r[2]}] "
              f"USD=${amt:.2f} rows={r[4]}")
    print(f"  MANUAL NOT EXISTS TOTAL USD: ${manx_total:.2f}")

    print(f"\n  V03 TOTAL (AUTO + MANUAL_NOT_EXISTS) = "
          f"${auto_total:.2f} + ${manx_total:.2f} = ${auto_total + manx_total:.2f}")

    # T4 Script sources
    print("\n--- T4 SCRIPT: Ps_Eor_Tax (Country=CA only) ---")
    cur.execute(Q_SCRIPT_AUTO, (EOR_ID, EMP_ID))
    s_auto = 0
    for r in cur.fetchall():
        amt = float(r[2])
        s_auto += amt
        print(f"  TaxType={r[0]:>6} ({r[1]:<35}) USD=${amt:.2f} "
              f"CAD=${amt * RATE:.2f}")
    print(f"  SCRIPT AUTO TOTAL USD: ${s_auto:.2f}")

    print("\n--- T4 SCRIPT: Tc_Timecard_Deduction (16 employees) ---")
    cur.execute(Q_SCRIPT_MANUAL, (EOR_ID, EMP_ID))
    s_man = 0
    for r in cur.fetchall():
        amt = float(r[2])
        s_man += amt
        print(f"  TaxType={r[0]:>6} ({r[1]:<35}) DedType={r[3]} "
              f"USD=${amt:.2f} CAD=${amt * RATE:.2f}")
    print(f"  SCRIPT MANUAL TOTAL USD: ${s_man:.2f}")

    s_total = s_auto + s_man
    # T4 excludes QC PIT (13330) from Box 22
    print(f"\n  T4 SCRIPT TOTAL (excl 13330) in USD: ${s_total:.2f}")
    print(f"  T4 SCRIPT TOTAL in CAD: ${s_total * RATE:.2f}")
    print(f"  Comparison divides CAD by {RATE} → USD = ${s_total:.2f}")

    # Summary
    print(f"\n{'=' * 100}")
    v03 = auto_total + manx_total
    print(f"V03 Excel tax (excl 13330): ${v03:.2f}")
    print(f"T4 Script tax (excl 13330): ${s_total:.2f}")
    print(f"DELTA: ${v03 - s_total:.2f}")
    print("=" * 100)

    cur.close()
    conn.close()


if __name__ == "__main__":
    main()
