"""Independent recalculation queries for verifying .dat output values.

These queries go directly to source tables (NOT script temp tables).
Income boxes use taxable gross from Tc_Timecard_Gross + Tc_Expense +
Tc_Other_Pay (Is_Taxable=1) — fully independent from tax engine.
Tax boxes use Ps_Eor_Tax.Amount.
  T4 Box 14: Taxable gross per employee per province.
  T4A Box 048: Taxable gross per corporation.
  RL-1 Box A: Taxable gross per QC employee (ROUND, not CAST).
  T4 Box 22: PIT (QC zeroed) + prorated FIT.
  T4A Box 022: CA tax only (QC PIT zeroed); no US FIT per CRA.
  RL-1 Box E: QC PIT Tax_Type_Id 13330 (ROUND, not CAST).
"""
from typing import Dict

from config import ScriptParams, TAX_TYPE_IDS, DBConfig

_DB = DBConfig.from_env().schema


def _pye(year: int) -> str:
    """Prior year exclusion: exclude timecards adjusting prior-year ones."""
    return f"""AND NOT EXISTS (
        SELECT 1 FROM {_DB}.Tc_Timecard_Header adj
        JOIN {_DB}.Ps_Pay_Sheet pso
            ON pso.Pay_Sheet_Id = adj.Pay_Sheet_Id AND pso.Is_Deleted = 0
        WHERE adj.Is_Deleted = 0
          AND adj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
          AND pso.Pay_Year < {year})"""


# --- INCOME (Tc_Timecard_Gross + Tc_Expense + Tc_Other_Pay) ---

def _gross_src(p, table, amt, emp_col, emp_flt, state_flt="", loc="src"):
    """Single gross source SELECT with standard joins and filters."""
    return f"""
    SELECT {emp_col}, projloc.State, {amt} * {p.exchange_rate} AS amount
    FROM {_DB}.{table} src
    JOIN {_DB}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = src.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {_DB}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {_DB}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {_DB}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = {loc}.Project_Location_Id
        AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND src.Is_Deleted = 0
      AND src.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND projloc.State != ''
      {emp_flt} {state_flt} {_pye(p.p_year)}"""


def _all_gross(p, emp_col, emp_flt, state_flt=""):
    """UNION ALL of three taxable gross sources."""
    g = _gross_src(p, "Tc_Timecard_Gross", "src.G_Gross",
                   emp_col, emp_flt, state_flt)
    e = _gross_src(p, "Tc_Expense", "src.Expense_Amount",
                   emp_col, emp_flt, state_flt)
    o = _gross_src(p, "Tc_Other_Pay", "src.Other_Pay_Total_Gross",
                   emp_col, emp_flt, state_flt, loc="tch")
    return f"({g} UNION ALL {e} UNION ALL {o})"


def _t4_box14_sql(p: ScriptParams) -> str:
    """T4 Box 14: Total taxable gross per employee per province."""
    union = _all_gross(p, "emp.Eor_Employee_Id",
                       "AND emp.Employee_Type_Id != 2")
    return f"""
    SELECT Eor_Employee_Id, State,
           CAST(ROUND(SUM(amount) * 100, 0) AS INT) AS box14_cents
    FROM {union} combined
    GROUP BY Eor_Employee_Id, State
    """


def _t4a_box048_sql(p: ScriptParams) -> str:
    """T4A Box 048: Total taxable gross per corporation."""
    union = _all_gross(p, "emp.Eor_Loan_Out_Corp_Id",
                       "AND emp.Employee_Type_Id = 2")
    return f"""
    SELECT Eor_Loan_Out_Corp_Id,
           CAST(ROUND(SUM(amount) * 100, 0) AS INT) AS box048_cents
    FROM {union} combined
    GROUP BY Eor_Loan_Out_Corp_Id
    """


def _rl1_box_a_sql(p: ScriptParams) -> str:
    """RL-1 Box A: Total taxable gross per QC employee (uses ROUND)."""
    union = _all_gross(p, "emp.Eor_Employee_Id",
                       "AND emp.Employee_Type_Id != 2",
                       "AND projloc.State = 'QC'")
    return f"""
    SELECT Eor_Employee_Id,
           CAST(ROUND(SUM(amount) * 100, 0) AS INT) AS box_a_cents
    FROM {union} combined
    GROUP BY Eor_Employee_Id
    """


# --- TAX (Ps_Eor_Tax.Amount) ---

def _tax_joins() -> str:
    return f"""
    FROM {_DB}.Ps_Eor_Tax tax
    JOIN {_DB}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
    JOIN {_DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
    JOIN {_DB}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
    JOIN {_DB}.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id"""


_TF_BASE = """ps.Pay_Year = {year} AND ig.Eor_Id = {eor_id}
    AND ig.Is_Sent_To_Accounting = 1 AND ps.Is_Deleted = 0
    AND tch.Is_Deleted = 0 AND ig.Is_Deleted = 0
    AND tax.Is_Deleted = 0 AND pt.Is_Deleted = 0"""

# T4/RL-1: Canadian tax only. T4A: include 9074 (Canada FWT for corporations).
_TF = _TF_BASE + " AND pt.Country = 'CA'"
_TF_T4A = _TF_BASE + " AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)"


def _pg(p, table, amt, loc="src"):
    """Proration gross source (matches script's #gross_details_T4)."""
    return f"""SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
        projloc.State, {amt} * {p.exchange_rate} AS amount
    FROM {_DB}.{table} src
    JOIN {_DB}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = src.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {_DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {_DB}.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {_DB}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = {loc}.Project_Location_Id AND projloc.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND src.Is_Deleted = 0
      AND src.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND src.Work_State = projloc.State AND emp.Employee_Type_Id != 2 {_pye(p.p_year)}"""


def _t4_box22_sql(p: ScriptParams) -> str:
    """T4 Box 22: Provincial PIT (QC zeroed) + prorated FIT."""
    tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
    pye = _pye(p.p_year)
    return f"""
    WITH pit_by_province AS (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
                     THEN 0.0
                     ELSE tax.Amount * {p.exchange_rate}
                END) AS pit_amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type != '80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.State
    ),
    fit_per_timecard AS (
        SELECT tch.Timecard_Header_Id, emp.Eor_Employee_Id,
            SUM(tax.Amount * {p.exchange_rate}) AS fit_amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id != 2
            AND pt.Tax_Type = '80-000-0000-FIT-000' {pye}
        GROUP BY tch.Timecard_Header_Id, emp.Eor_Employee_Id
    ),
    gross_by_province AS (
        SELECT Timecard_Header_Id, Eor_Employee_Id, State AS Work_State,
            SUM(amount) AS prov_gross
        FROM ({_pg(p, "Tc_Timecard_Gross", "src.G_Gross")}
          UNION ALL {_pg(p, "Tc_Expense", "src.Expense_Amount")}
          UNION ALL {_pg(p, "Tc_Other_Pay", "src.Other_Pay_Total_Gross", "tch")}
        ) sub
        GROUP BY Timecard_Header_Id, Eor_Employee_Id, State
    ),
    prorated_fit AS (
        SELECT g.Eor_Employee_Id, g.Work_State,
            SUM(f.fit_amount * g.prov_gross
                / NULLIF(gt.total_gross, 0)) AS prorated_fit
        FROM gross_by_province g
        JOIN fit_per_timecard f
            ON f.Timecard_Header_Id = g.Timecard_Header_Id
            AND f.Eor_Employee_Id = g.Eor_Employee_Id
        JOIN (SELECT Timecard_Header_Id, Eor_Employee_Id,
                SUM(prov_gross) AS total_gross FROM gross_by_province
                GROUP BY Timecard_Header_Id, Eor_Employee_Id) gt
            ON gt.Timecard_Header_Id = g.Timecard_Header_Id
            AND gt.Eor_Employee_Id = g.Eor_Employee_Id
        GROUP BY g.Eor_Employee_Id, g.Work_State
    )
    SELECT
        COALESCE(a.Eor_Employee_Id, p.Eor_Employee_Id) AS Eor_Employee_Id,
        COALESCE(a.State, p.Work_State) AS State,
        CAST(ROUND((COALESCE(a.pit_amount, 0) + COALESCE(p.prorated_fit, 0))
             * 100, 0) AS INT) AS box22_cents
    FROM pit_by_province a
    FULL OUTER JOIN prorated_fit p
        ON a.Eor_Employee_Id = p.Eor_Employee_Id
        AND a.State = p.Work_State
    """


def _t4a_box022_sql(p: ScriptParams) -> str:
    """T4A Box 022: tax per corporation (QC PIT zeroed, includes 9074)."""
    tf = _TF_T4A.format(year=p.p_year, eor_id=p.p_eor_id)
    return f"""
    SELECT emp.Eor_Loan_Out_Corp_Id,
        CAST(ROUND(SUM(CASE WHEN pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
                      THEN 0.0
                      ELSE tax.Amount * {p.exchange_rate}
                 END) * 100, 0) AS INT) AS box022_cents
    {_tax_joins()}
    JOIN {_DB}.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
    WHERE {tf} AND emp.Employee_Type_Id = 2
        {_pye(p.p_year)}
    GROUP BY emp.Eor_Loan_Out_Corp_Id
    """


def _rl1_box_e_sql(p: ScriptParams) -> str:
    """RL-1 Box E: QC PIT (Tax_Type_Id 13330) per employee (uses ROUND)."""
    tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
    return f"""
    SELECT emp.Eor_Employee_Id,
        CAST(ROUND(SUM(tax.Amount * {p.exchange_rate}) * 100, 0)
             AS INT) AS box_e_cents
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
        {_pye(p.p_year)}
    GROUP BY emp.Eor_Employee_Id
    """


# --- Execution helpers ---

def _execute_recalc(conn, sql: str) -> Dict:
    """Execute a recalculation query, return dict keyed by first N-1 cols."""
    cursor = conn.cursor()
    cursor.execute(sql)
    rows = cursor.fetchall()
    cursor.close()
    result = {}
    for row in rows:
        key = tuple(row[:-1])
        result[key] = int(row[-1])
    return result


def run_t4_recalc(conn, params: ScriptParams) -> Dict:
    return {
        "box14": _execute_recalc(conn, _t4_box14_sql(params)),
        "box22": _execute_recalc(conn, _t4_box22_sql(params)),
    }


def run_t4a_recalc(conn, params: ScriptParams) -> Dict:
    return {
        "box048": _execute_recalc(conn, _t4a_box048_sql(params)),
        "box022": _execute_recalc(conn, _t4a_box022_sql(params)),
    }


def run_rl1_recalc(conn, params: ScriptParams) -> Dict:
    return {
        "box_a": _execute_recalc(conn, _rl1_box_a_sql(params)),
        "box_e": _execute_recalc(conn, _rl1_box_e_sql(params)),
    }


def get_employee_name_map(conn, eor_id: int) -> Dict:
    """Map Eor_Employee_Id -> (UPPER(Last_Name), UPPER(First_Name)).

    Looks up all employees who had pay activity for the given EOR
    (via invoice group), regardless of emp.Eor_Id assignment.
    """
    cursor = conn.cursor()
    cursor.execute(f"""
    SELECT DISTINCT emp.Eor_Employee_Id,
           UPPER(em.Last_Name), UPPER(em.First_Name)
    FROM {_DB}.Eo_Eor_Employee emp
    JOIN {_DB}.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    JOIN {_DB}.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = emp.Eor_Employee_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    WHERE ig.Eor_Id = {eor_id}
    """)
    result = {}
    for row in cursor.fetchall():
        result[row[0]] = (row[1].strip(), row[2].strip())
    cursor.close()
    return result
