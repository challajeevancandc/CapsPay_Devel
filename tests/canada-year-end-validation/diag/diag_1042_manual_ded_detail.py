"""Detail check on NRA employee 1964587 with manual deductions."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent))

import pyodbc
from config import DBConfig

def main():
    cfg = DBConfig.from_env()
    conn = pyodbc.connect(cfg.connection_string)

    # Check employee details and whether they have any gross/tax
    sql = """
    SELECT 'Employee' AS item,
           ee.Eor_Employee_Id, ee.Employee_Type_Id,
           empm.First_Name, empm.Last_Name, empm.SSN
    FROM CapsPay.Eo_Eor_Employee ee
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
    WHERE ee.Eor_Employee_Id = 1964587;
    """
    cursor = conn.cursor()
    cursor.execute(sql)
    row = cursor.fetchone()
    print(f"Employee: {row[3]} {row[4]}, Type={row[2]}, SSN={row[5]}")

    # Check Ps_Eor_Tax for Tax_Type_Id=13181
    sql2 = """
    SELECT COUNT(*) AS tax_rows, SUM(tax.Amount) AS tax_total
    FROM CapsPay.Ps_Eor_Tax tax
        JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    WHERE ps.Eor_Employee_Id = 1964587
          AND ps.Pay_Year = 2025
          AND tax.Tax_Type_Id = 13181
          AND tax.Is_Deleted = 0;
    """
    cursor.execute(sql2)
    row2 = cursor.fetchone()
    print(f"Ps_Eor_Tax (13181): {row2[0]} rows, total=${row2[1]}")

    cursor.close()
    conn.close()

if __name__ == "__main__":
    main()
