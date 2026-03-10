"""Independent recalc queries for 1042-S validation.

These queries calculate expected values directly from the database,
completely independent of the CPY-3552 script logic.
"""
from decimal import Decimal
from config import DBConfig

PAY_YEAR = 2025
NRA_EMPLOYEE_TYPES = (3, 13)  # NRAWV, NRA30
NRA_TAX_TYPE_ID = 13181       # 30% NRA federal withholding


def get_expected_individuals(conn, eor_id: int) -> list:
    """Independently calculate expected 1042-S individual records.

    Returns list of dicts with: eor_employee_id, gross, tax, name,
    address fields, ssn, employee_type_id.
    """
    sql = """
    -- Step 1: Find NRA employees with pay in the year for this EOR
    -- Step 2: Calculate gross (Tc_Timecard_Gross + Tc_Expense + Tc_Other_Pay, US only)
    -- Step 3: Calculate tax (Ps_Eor_Tax, Tax_Type_Id=13181)
    -- Step 4: Exclude if both gross=0 and tax=0
    -- Step 5: Get name, address, SSN

    WITH nra_employees AS (
        SELECT DISTINCT ps.Eor_Employee_Id
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = ps.Eor_Employee_Id
                   AND ee.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
        WHERE ps.Pay_Year = ?
              AND ps.Is_Deleted = 0
              AND ig.Is_Sent_To_Accounting = 1
              AND ig.Eor_Id = ?
              AND ee.Employee_Type_Id IN (3, 13)
              AND ee.Eor_Loan_Out_Corp_Id IS NULL
              AND empm.Last_Name != 'Test'
    ),
    -- Gross from Tc_Timecard_Gross (US, taxable)
    gross_tcg AS (
        SELECT ps.Eor_Employee_Id, SUM(tcg.G_Gross) AS Gross
        FROM nra_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
            JOIN CapsPay.Cl_Project_Location projloc
                ON projloc.Project_Location_Id = tcg.Project_Location_Id
                   AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'US'
              AND NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ps.Eor_Employee_Id
    ),
    -- Gross from Tc_Expense (US)
    gross_exp AS (
        SELECT ps.Eor_Employee_Id, SUM(tcg.Expense_Amount) AS Gross
        FROM nra_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Expense tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            JOIN CapsPay.Cl_Project_Location projloc
                ON projloc.Project_Location_Id = tcg.Project_Location_Id
                   AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'US'
              AND NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ps.Eor_Employee_Id
    ),
    -- Gross from Tc_Other_Pay (US)
    gross_oth AS (
        SELECT ps.Eor_Employee_Id, SUM(tcg.Other_Pay_Total_Gross) AS Gross
        FROM nra_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Other_Pay tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            JOIN CapsPay.Cl_Project_Location projloc
                ON projloc.Project_Location_Id = tch.Project_Location_Id
                   AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'US'
              AND NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ps.Eor_Employee_Id
    ),
    -- Tax from Ps_Eor_Tax (Tax_Type_Id=13181)
    tax_amounts AS (
        SELECT ps.Eor_Employee_Id, SUM(tax.Amount) AS TaxAmount
        FROM nra_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Ps_Eor_Tax tax
                ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tax.Is_Deleted = 0 AND tax.Tax_Type_Id = 13181
        WHERE NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ps.Eor_Employee_Id
    )
    SELECT
        nra.Eor_Employee_Id,
        ee.Employee_Type_Id,
        UPPER(CONCAT(empm.First_Name, ' ',
              ISNULL(empm.Middle_Initial, ''), ' ', empm.Last_Name)) AS Name,
        empm.SSN,
        ISNULL(g1.Gross, 0) + ISNULL(g2.Gross, 0) + ISNULL(g3.Gross, 0) AS Gross,
        ISNULL(t.TaxAmount, 0) AS Tax,
        UPPER(addr.Country) AS RecipientCountry,
        UPPER(CONCAT(addr.Addr_Line_1,
              IIF(addr.Addr_Line_2 IS NULL, '', ' '),
              ISNULL(addr.Addr_Line_2, ''))) AS RecipientAddress,
        UPPER(addr.City) AS RecipientCity,
        UPPER(ISNULL(addr.State, '')) AS RecipientState,
        UPPER(addr.Zip) AS RecipientZip
    FROM nra_employees nra
        JOIN CapsPay.Eo_Eor_Employee ee
            ON ee.Eor_Employee_Id = nra.Eor_Employee_Id AND ee.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
        OUTER APPLY (
            SELECT TOP 1 addr.Country, addr.Addr_Line_1, addr.Addr_Line_2,
                   addr.City, addr.State, addr.Zip
            FROM CapsPay.Eo_Eor_Employee_Address addr
            WHERE addr.Eor_Employee_Id = nra.Eor_Employee_Id
                  AND addr.Is_Latest = 1
            ORDER BY addr.Eor_Employee_Address_Id DESC
        ) addr
        LEFT JOIN gross_tcg g1 ON g1.Eor_Employee_Id = nra.Eor_Employee_Id
        LEFT JOIN gross_exp g2 ON g2.Eor_Employee_Id = nra.Eor_Employee_Id
        LEFT JOIN gross_oth g3 ON g3.Eor_Employee_Id = nra.Eor_Employee_Id
        LEFT JOIN tax_amounts t ON t.Eor_Employee_Id = nra.Eor_Employee_Id
    WHERE NOT (
        ISNULL(g1.Gross, 0) + ISNULL(g2.Gross, 0) + ISNULL(g3.Gross, 0) = 0
        AND ISNULL(t.TaxAmount, 0) = 0
    )
    ORDER BY nra.Eor_Employee_Id;
    """
    params = (
        PAY_YEAR, eor_id,        # nra_employees
        PAY_YEAR, eor_id, PAY_YEAR,  # gross_tcg
        PAY_YEAR, eor_id, PAY_YEAR,  # gross_exp
        PAY_YEAR, eor_id, PAY_YEAR,  # gross_oth
        PAY_YEAR, eor_id, PAY_YEAR,  # tax_amounts
    )
    cursor = conn.cursor()
    cursor.execute(sql, params)
    columns = [desc[0] for desc in cursor.description]
    rows = cursor.fetchall()
    cursor.close()

    results = []
    for row in rows:
        rec = {}
        for i, col in enumerate(columns):
            rec[col] = row[i]
        results.append(rec)
    return results


def get_expected_loanouts(conn, eor_id: int) -> list:
    """Independently calculate expected 1042-S loan-out corporation records.

    Returns list of dicts with: eor_loan_out_corp_id, gross, tax,
    corp_name, address fields, fed_id.
    """
    sql = """
    WITH nra_loanout_employees AS (
        SELECT DISTINCT ps.Eor_Employee_Id, ee.Eor_Loan_Out_Corp_Id
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = ps.Eor_Employee_Id
                   AND ee.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
        WHERE ps.Pay_Year = ?
              AND ps.Is_Deleted = 0
              AND ig.Is_Sent_To_Accounting = 1
              AND ig.Eor_Id = ?
              AND ee.Employee_Type_Id IN (3, 13)
              AND ee.Eor_Loan_Out_Corp_Id IS NOT NULL
              AND empm.Last_Name != 'Test'
    ),
    -- Tax by loan-out corp
    tax_by_corp AS (
        SELECT ee.Eor_Loan_Out_Corp_Id, SUM(tax.Amount) AS TaxAmount
        FROM nra_loanout_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = ps.Eor_Employee_Id AND ee.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Ps_Eor_Tax tax
                ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tax.Is_Deleted = 0 AND tax.Tax_Type_Id = 13181
        WHERE NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ee.Eor_Loan_Out_Corp_Id
    ),
    -- Gross by loan-out corp (Tc_Timecard_Gross, US, taxable)
    gross_tcg AS (
        SELECT ee.Eor_Loan_Out_Corp_Id, SUM(tcg.G_Gross) AS Gross
        FROM nra_loanout_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = ps.Eor_Employee_Id AND ee.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0 AND tcg.Is_Taxable = 1
            JOIN CapsPay.Cl_Project_Location projloc
                ON projloc.Project_Location_Id = tcg.Project_Location_Id
                   AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'US'
              AND NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ee.Eor_Loan_Out_Corp_Id
    ),
    -- Gross from Tc_Expense (US) by corp
    gross_exp AS (
        SELECT ee.Eor_Loan_Out_Corp_Id, SUM(tcg.Expense_Amount) AS Gross
        FROM nra_loanout_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = ps.Eor_Employee_Id AND ee.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Expense tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
            JOIN CapsPay.Cl_Project_Location projloc
                ON projloc.Project_Location_Id = tcg.Project_Location_Id
                   AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'US'
              AND NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ee.Eor_Loan_Out_Corp_Id
    ),
    -- Gross from Tc_Other_Pay (US) by corp
    gross_oth AS (
        SELECT ee.Eor_Loan_Out_Corp_Id, SUM(tcg.Other_Pay_Total_Gross) AS Gross
        FROM nra_loanout_employees nra
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
                   AND ps.Is_Deleted = 0 AND ps.Pay_Year = ?
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = ?
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = ps.Eor_Employee_Id AND ee.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Other_Pay tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
            JOIN CapsPay.Cl_Project_Location projloc
                ON projloc.Project_Location_Id = tch.Project_Location_Id
                   AND projloc.Is_Deleted = 0
        WHERE projloc.Country = 'US'
              AND NOT EXISTS (
                  SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                      JOIN CapsPay.Ps_Pay_Sheet pso
                          ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
                  WHERE tcho.Is_Deleted = 0
                        AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                        AND pso.Pay_Year < ?
              )
        GROUP BY ee.Eor_Loan_Out_Corp_Id
    )
    SELECT
        t.Eor_Loan_Out_Corp_Id,
        UPPER(loc.Corp_Name) AS CorpName,
        loc.Fed_Id,
        ISNULL(g1.Gross, 0) + ISNULL(g2.Gross, 0) + ISNULL(g3.Gross, 0) AS Gross,
        ISNULL(t.TaxAmount, 0) AS Tax,
        UPPER(ISNULL(loc.Country, '')) AS RecipientCountry,
        UPPER(CONCAT(loc.Addr_Line_1,
              IIF(loc.Addr_Line_2 IS NULL, '', ' '),
              ISNULL(loc.Addr_Line_2, ''))) AS RecipientAddress,
        UPPER(ISNULL(loc.City, '')) AS RecipientCity,
        UPPER(ISNULL(loc.State, '')) AS RecipientState,
        UPPER(ISNULL(loc.Zip, '')) AS RecipientZip
    FROM tax_by_corp t
        JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id
               AND loc.Is_Deleted = 0
        LEFT JOIN gross_tcg g1 ON g1.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id
        LEFT JOIN gross_exp g2 ON g2.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id
        LEFT JOIN gross_oth g3 ON g3.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id
    WHERE NOT (
        ISNULL(g1.Gross, 0) + ISNULL(g2.Gross, 0) + ISNULL(g3.Gross, 0) = 0
        AND ISNULL(t.TaxAmount, 0) = 0
    )
    ORDER BY t.Eor_Loan_Out_Corp_Id;
    """
    params = (
        PAY_YEAR, eor_id,                # nra_loanout_employees
        PAY_YEAR, eor_id, PAY_YEAR,      # tax_by_corp
        PAY_YEAR, eor_id, PAY_YEAR,      # gross_tcg
        PAY_YEAR, eor_id, PAY_YEAR,      # gross_exp
        PAY_YEAR, eor_id, PAY_YEAR,      # gross_oth
    )
    cursor = conn.cursor()
    cursor.execute(sql, params)
    columns = [desc[0] for desc in cursor.description]
    rows = cursor.fetchall()
    cursor.close()

    results = []
    for row in rows:
        rec = {}
        for i, col in enumerate(columns):
            rec[col] = row[i]
        results.append(rec)
    return results


def get_eor_info(conn, eor_id: int) -> dict:
    """Get EOR company info for withholding agent fields."""
    sql = """
    SELECT Fed_Id, UPPER(Corp_Name) AS Corp_Name,
           UPPER(CONCAT(Addr_Line_1, ' ', Addr_Line_2)) AS Address,
           UPPER(City) AS City, UPPER(State) AS State,
           UPPER(Zip) AS Zip, UPPER(Country) AS Country
    FROM CapsPay.Aa_Eor WHERE Eor_Id = ?;
    """
    cursor = conn.cursor()
    cursor.execute(sql, (eor_id,))
    row = cursor.fetchone()
    cursor.close()
    if not row:
        return {}
    return {
        "Fed_Id": row[0], "Corp_Name": row[1], "Address": row[2],
        "City": row[3], "State": row[4], "Zip": row[5], "Country": row[6],
    }
