"""Independent recalculation queries for verifying .dat output values.

These queries go directly to source tables (NOT script temp tables).
They implement the spec business rules independently of the SQL scripts.
"""
from decimal import Decimal
from typing import Dict, Tuple

from config import ScriptParams, TAX_TYPE_IDS

# Common WHERE clause fragment for timecard filtering
_TIMECARD_FILTER = """
    ps.Pay_Year = {year}
    AND ig.Eor_Id = {eor_id}
    AND ig.Is_Sent_To_Accounting = 1
    AND ps.Is_Deleted = 0
    AND tch.Is_Deleted = 0
    AND ig.Is_Deleted = 0
    AND tax.Is_Deleted = 0
    AND pt.Country = 'CA'
    AND pt.Is_Deleted = 0
    AND emp.Last_Name != 'TEST'
"""

_PRIOR_YEAR_EXCLUSION = """
    AND NOT EXISTS (
        SELECT 1 FROM CapsPay.Tc_Timecard_Header adj
        WHERE adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
          AND adj.Is_Deleted = 0
          AND EXISTS (
              SELECT 1 FROM CapsPay.Ps_Pay_Sheet ps2
              JOIN CapsPay.Pr_Invoice_Group ig2
                ON ig2.Invoice_Group_Id = ps2.Invoice_Group_Id
              WHERE ps2.Pay_Sheet_Id = adj.Pay_Sheet_Id
                AND ps2.Pay_Year < {year}
          )
    )
"""

_BASE_JOINS = """
    FROM CapsPay.Ps_Eor_Tax tax
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id
"""


def _t4_box14_sql(p: ScriptParams) -> str:
    """T4 Box 14: SUM(Amount_Calculated_On * rate) per employee per province.

    Excludes FIT (prorated separately) and Quebec PIT (zeroed for T4).
    """
    return f"""
    SELECT
        emp.Eor_Employee_Id,
        pt.State,
        CAST(SUM(tax.Amount_Calculated_On * {p.exchange_rate}) * 100 AS INT)
            AS box14_cents
    {_BASE_JOINS}
    WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
        AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type != '80-000-0000-FIT-000'
        {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
    GROUP BY emp.Eor_Employee_Id, pt.State
    """


def _t4_box22_sql(p: ScriptParams) -> str:
    """T4 Box 22: Prorated FIT + PIT per employee per province.

    Quebec PIT zeroed. Uses CTE chain for FIT proration.
    """
    return f"""
    WITH actual_taxes AS (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
                     THEN 0.0
                     ELSE tax.Amount * {p.exchange_rate}
                END) AS pit_amount
        {_BASE_JOINS}
        WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
            AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000'
            {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
        GROUP BY emp.Eor_Employee_Id, pt.State
    ),
    fit_per_timecard AS (
        SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
            SUM(tax.Amount * {p.exchange_rate}) AS fit_amount
        {_BASE_JOINS}
        WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
            AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type = '80-000-0000-FIT-000'
            {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
        GROUP BY tch.Timecard_Header_Id, emp.Eor_Employee_Id
    ),
    gross_by_province AS (
        SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
            projloc.State AS Work_State,
            SUM(g.G_Gross * {p.exchange_rate}) AS prov_gross
        FROM CapsPay.Tc_Timecard_Gross g
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = g.Timecard_Header_Id
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Master em
            ON em.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
        JOIN CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = g.Project_Location_Id
        WHERE ps.Pay_Year = {p.p_year}
            AND ig.Eor_Id = {p.p_eor_id}
            AND ig.Is_Sent_To_Accounting = 1
            AND projloc.Country = 'CA'
            AND g.Is_Taxable = 1
            AND emp.Employee_Type_Id != 2
            AND em.Last_Name != 'TEST'
        GROUP BY tch.Timecard_Header_Id, emp.Eor_Employee_Id, projloc.State
    ),
    prorated_fit AS (
        SELECT g.Eor_Employee_Id, g.Work_State,
            SUM(f.fit_amount * g.prov_gross
                / NULLIF(gt.total_gross, 0)) AS prorated_fit
        FROM gross_by_province g
        JOIN fit_per_timecard f
            ON f.Timecard_Header_Id = g.Timecard_Header_Id
            AND f.Eor_Employee_Id = g.Eor_Employee_Id
        JOIN (
            SELECT Timecard_Header_Id, Eor_Employee_Id,
                SUM(prov_gross) AS total_gross
            FROM gross_by_province
            GROUP BY Timecard_Header_Id, Eor_Employee_Id
        ) gt ON gt.Timecard_Header_Id = g.Timecard_Header_Id
            AND gt.Eor_Employee_Id = g.Eor_Employee_Id
        GROUP BY g.Eor_Employee_Id, g.Work_State
    )
    SELECT
        COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id) AS Eor_Employee_Id,
        COALESCE(a.State, p.Work_State) AS State,
        CAST((COALESCE(a.pit_amount, 0) + COALESCE(p.prorated_fit, 0))
             * 100 AS INT) AS box22_cents
    FROM actual_taxes a
    FULL OUTER JOIN prorated_fit p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id
        AND a.State = p.Work_State
    """


def _t4a_box048_sql(p: ScriptParams) -> str:
    """T4A Box 048: SUM(Amount_Calculated_On * rate) per corporation."""
    return f"""
    SELECT
        loc.Eor_Loan_Out_Corp_Id,
        CAST(SUM(tax.Amount_Calculated_On * {p.exchange_rate}) * 100 AS INT)
            AS box048_cents
    {_BASE_JOINS}
    JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
    WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
        AND emp.Employee_Type_Id = 2
        AND pt.Tax_Type != '80-000-0000-FIT-000'
        {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
    GROUP BY loc.Eor_Loan_Out_Corp_Id
    """


def _t4a_box022_sql(p: ScriptParams) -> str:
    """T4A Box 022: Federal + all PIT except QC, per corporation."""
    return f"""
    SELECT
        loc.Eor_Loan_Out_Corp_Id,
        CAST(SUM(
            CASE WHEN pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
                 THEN 0.0
                 ELSE tax.Amount * {p.exchange_rate}
            END
        ) * 100 AS INT) AS box022_cents
    {_BASE_JOINS}
    JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
    WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
        AND emp.Employee_Type_Id = 2
        {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
    GROUP BY loc.Eor_Loan_Out_Corp_Id
    """


def _rl1_box_a_sql(p: ScriptParams) -> str:
    """RL-1 Box A: SUM(Amount_Calculated_On * rate) for QC only."""
    return f"""
    SELECT
        emp.Eor_Employee_Id,
        CAST(SUM(tax.Amount_Calculated_On * {p.exchange_rate}) * 100 AS INT)
            AS box_a_cents
    {_BASE_JOINS}
    WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
        AND emp.Employee_Type_Id != 2
        AND pt.State = 'QC'
        AND pt.Tax_Type != '80-000-0000-FIT-000'
        {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
    GROUP BY emp.Eor_Employee_Id
    """


def _rl1_box_e_sql(p: ScriptParams) -> str:
    """RL-1 Box E: QC PIT (Tax_Type_Id 13330) per employee."""
    return f"""
    SELECT
        emp.Eor_Employee_Id,
        CAST(SUM(tax.Amount * {p.exchange_rate}) * 100 AS INT)
            AS box_e_cents
    {_BASE_JOINS}
    WHERE {_TIMECARD_FILTER.format(year=p.p_year, eor_id=p.p_eor_id)}
        AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
        {_PRIOR_YEAR_EXCLUSION.format(year=p.p_year)}
    GROUP BY emp.Eor_Employee_Id
    """


def _execute_recalc(conn, sql: str) -> Dict:
    """Execute a recalculation query, return dict keyed by first N-1 columns."""
    cursor = conn.cursor()
    cursor.execute(sql)
    rows = cursor.fetchall()
    cursor.close()
    result = {}
    for row in rows:
        key = tuple(row[:-1])  # All columns except last are the key
        value = int(row[-1])   # Last column is the calculated cents value
        result[key] = value
    return result


def run_t4_recalc(conn, params: ScriptParams) -> Dict:
    """Run T4 independent recalculation. Returns dict with box14 and box22."""
    return {
        "box14": _execute_recalc(conn, _t4_box14_sql(params)),
        "box22": _execute_recalc(conn, _t4_box22_sql(params)),
    }


def run_t4a_recalc(conn, params: ScriptParams) -> Dict:
    """Run T4A independent recalculation."""
    return {
        "box048": _execute_recalc(conn, _t4a_box048_sql(params)),
        "box022": _execute_recalc(conn, _t4a_box022_sql(params)),
    }


def run_rl1_recalc(conn, params: ScriptParams) -> Dict:
    """Run RL-1 independent recalculation."""
    return {
        "box_a": _execute_recalc(conn, _rl1_box_a_sql(params)),
        "box_e": _execute_recalc(conn, _rl1_box_e_sql(params)),
    }
