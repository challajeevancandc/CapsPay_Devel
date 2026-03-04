"""Independent recalculation queries for verifying .dat output values."""
from typing import Dict

from config import ScriptParams, TAX_TYPE_IDS, DBConfig, MANUAL_DED_ONLY_EMPLOYEES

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
    GROUP BY Eor_Employee_Id, State"""


def _t4a_box048_sql(p: ScriptParams) -> str:
    """T4A Box 048: Total taxable gross per corporation."""
    union = _all_gross(p, "emp.Eor_Loan_Out_Corp_Id",
                       "AND emp.Employee_Type_Id = 2")
    return f"""
    SELECT Eor_Loan_Out_Corp_Id,
           CAST(ROUND(SUM(amount) * 100, 0) AS INT) AS box048_cents
    FROM {union} combined
    GROUP BY Eor_Loan_Out_Corp_Id"""


def _rl1_box_a_sql(p: ScriptParams) -> str:
    """RL-1 Box A: Total taxable gross per QC employee (uses ROUND)."""
    union = _all_gross(p, "emp.Eor_Employee_Id",
                       "AND emp.Employee_Type_Id != 2",
                       "AND projloc.State = 'QC'")
    return f"""
    SELECT Eor_Employee_Id,
           CAST(ROUND(SUM(amount) * 100, 0) AS INT) AS box_a_cents
    FROM {union} combined
    GROUP BY Eor_Employee_Id"""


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
_TF = _TF_BASE + " AND pt.Country = 'CA'"
_TF_T4A = _TF_BASE + " AND (pt.Country = 'CA' OR pt.Tax_Type_Id = 9074)"


def _proration_gross_src(p, table, amt, state_flt=""):
    """Gross source for FIT proration — keyed by (Pay_Sheet_Id, is_negative)."""
    loc = "tch" if table == "Tc_Other_Pay" else "tcg"
    return f"""SELECT ps.Pay_Sheet_Id, emp.Eor_Employee_Id,
        tcg.Work_State, {amt} AS G_Gross,
        ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
    FROM {_DB}.{table} tcg
    JOIN {_DB}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {_DB}.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {_DB}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {_DB}.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = {loc}.Project_Location_Id
        AND projloc.Is_Deleted = 0
    LEFT JOIN {_DB}.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
        AND tcha.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcg.Is_Deleted = 0
      AND tcg.Is_Taxable = 1 AND projloc.Country = 'CA'
      AND emp.Employee_Type_Id != 2 {state_flt} {_pye(p.p_year)}"""


def _manual_ded_tax(p, emp_flt="AND emp.Employee_Type_Id != 2",
                    prov_filter="IN ('AB','BC','MB','NB','NL','NS','NT','NU','ON','PE','SK','YT')"):
    """Manual deduction tax (Deduction_Class_Id=13) per employee per province.

    Province filter: validates mapped state is a real CA province/territory.
    Default excludes QC (CRA RC4120: QC income tax -> RL-1 Box E, not T4 Box 22).
    Also rejects non-province deduction types (CPP/EI adjustments etc.).
    """
    return f"""SELECT emp.Eor_Employee_Id,
        UPPER(REPLACE(dedtype.Deduction_Type, 'can-', '')) AS State,
        SUM(tcd.Amount * {p.exchange_rate}) AS amount
    FROM {_DB}.Tc_Timecard_Deduction tcd
    JOIN {_DB}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {_DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {_DB}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {_DB}.Pr_Deduction_Type dedtype
        ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id AND dedtype.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcd.Is_Deleted = 0 {emp_flt}
      AND dedtype.Deduction_Class_Id = 13
      AND UPPER(REPLACE(dedtype.Deduction_Type, 'can-', '')) {prov_filter}
      AND emp.Eor_Employee_Id IN ({','.join(str(e) for e in sorted(MANUAL_DED_ONLY_EMPLOYEES))})
      {_pye(p.p_year)}
    GROUP BY emp.Eor_Employee_Id, UPPER(REPLACE(dedtype.Deduction_Type, 'can-', ''))"""


def _manual_fit_dist_sql(p: ScriptParams) -> str:
    """SQL to create temp tables distributing manual FIT across provinces.

    Manual-deduction employees' FIT (Deduction_Type='canada') cannot be
    prorated by gross (no Canadian gross). Distribute proportionally by PIT
    amounts per province. CRA RC4120: all deducted tax must be in Box 22.
    """
    tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
    pye = _pye(p.p_year)
    QC = TAX_TYPE_IDS['QC_PIT']
    emp_list = ','.join(str(e) for e in sorted(MANUAL_DED_ONLY_EMPLOYEES))
    R = p.exchange_rate
    prov_list = "'AB','BC','MB','NB','NL','NS','NT','NU','ON','PE','SK','YT'"
    return f"""
    DROP TABLE IF EXISTS #rc_mf;
    SELECT emp.Eor_Employee_Id, SUM(tcd.Amount * {R}) AS total_fit
    INTO #rc_mf
    FROM {_DB}.Tc_Timecard_Deduction tcd
    JOIN {_DB}.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id AND tch.Is_Deleted = 0
    JOIN {_DB}.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    JOIN {_DB}.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN {_DB}.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN {_DB}.Pr_Deduction_Type dedtype
        ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id AND dedtype.Is_Deleted = 0
    WHERE ps.Pay_Year = {p.p_year} AND ig.Eor_Id = {p.p_eor_id}
      AND ig.Is_Sent_To_Accounting = 1 AND tcd.Is_Deleted = 0
      AND emp.Employee_Type_Id != 2
      AND dedtype.Deduction_Class_Id = 13
      AND dedtype.Deduction_Type = 'canada'
      AND emp.Eor_Employee_Id IN ({emp_list})
      {pye}
    GROUP BY emp.Eor_Employee_Id
    HAVING SUM(tcd.Amount) != 0;
    DROP TABLE IF EXISTS #rc_ppit;
    SELECT Eor_Employee_Id, State,
        CAST(SUM(amount) AS DECIMAL(20,2)) AS prov_amt
    INTO #rc_ppit
    FROM (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id={QC} THEN 0.0
                     ELSE tax.Amount*{R} END) AS amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id!=2
            AND pt.Tax_Type!='80-000-0000-FIT-000' {pye}
            AND emp.Eor_Employee_Id IN (SELECT Eor_Employee_Id FROM #rc_mf)
        GROUP BY emp.Eor_Employee_Id, pt.State
        UNION ALL
        {_manual_ded_tax(p)}
        UNION ALL
        SELECT Eor_Employee_Id, Work_State AS State,
            SUM(ISNULL(prorated_fit, 0)) AS amount
        FROM #rc_gps
        WHERE Eor_Employee_Id IN (SELECT Eor_Employee_Id FROM #rc_mf)
        GROUP BY Eor_Employee_Id, Work_State
    ) pp
    WHERE Eor_Employee_Id IN (SELECT Eor_Employee_Id FROM #rc_mf)
      AND State IN ({prov_list})
    GROUP BY Eor_Employee_Id, State
    HAVING SUM(amount) != 0;
    DROP TABLE IF EXISTS #rc_mfd;
    SELECT mf.Eor_Employee_Id, pp.State,
        CAST(ROUND(mf.total_fit_cents * pp.prov_amt
            / NULLIF(pp.emp_total, 0), 0) AS INT) AS fit_cents,
        ROW_NUMBER() OVER (PARTITION BY mf.Eor_Employee_Id
            ORDER BY pp.State) AS rn,
        mf.total_fit_cents
    INTO #rc_mfd
    FROM (SELECT Eor_Employee_Id,
            CAST(ROUND(total_fit * 100, 0) AS INT) AS total_fit_cents
          FROM #rc_mf) mf
    JOIN (SELECT Eor_Employee_Id, State, prov_amt,
            SUM(prov_amt) OVER (PARTITION BY Eor_Employee_Id) AS emp_total
          FROM #rc_ppit) pp ON pp.Eor_Employee_Id = mf.Eor_Employee_Id
    WHERE pp.prov_amt != 0;
    UPDATE d SET d.fit_cents = d.total_fit_cents - ISNULL((
        SELECT SUM(d2.fit_cents) FROM #rc_mfd d2
        WHERE d2.Eor_Employee_Id = d.Eor_Employee_Id AND d2.rn > 1
    ), 0) FROM #rc_mfd d WHERE d.rn = 1;"""


def _t4_box22_sql(p: ScriptParams) -> str:
    """T4 Box 22: PIT + per-pay-sheet prorated FIT, is_negative bucketed."""
    tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
    pye = _pye(p.p_year)
    FIT, QC = TAX_TYPE_IDS['FIT'], TAX_TYPE_IDS['QC_PIT']
    R = f"CONVERT(DECIMAL(8,4), {p.exchange_rate})"
    ins_tcg = _proration_gross_src(p, "Tc_Timecard_Gross", "tcg.G_Gross")
    ins_exp = _proration_gross_src(
        p, "Tc_Expense", "tcg.Expense_Amount",
        "AND tcg.Work_State = projloc.State")
    neg = "is_negative BIT NOT NULL DEFAULT 0"
    return f"""
    SET NOCOUNT ON;
    DROP TABLE IF EXISTS #rc_gd;
    CREATE TABLE #rc_gd (Pay_Sheet_Id BIGINT, Eor_Employee_Id INT,
        Work_State VARCHAR(50), G_Gross DECIMAL(20,6), {neg});
    INSERT INTO #rc_gd (Pay_Sheet_Id,Eor_Employee_Id,Work_State,G_Gross,is_negative)
    {ins_tcg};
    INSERT INTO #rc_gd (Pay_Sheet_Id,Eor_Employee_Id,Work_State,G_Gross,is_negative)
    {ins_exp};
    DROP TABLE IF EXISTS #rc_gps;
    CREATE TABLE #rc_gps (Pay_Sheet_Id BIGINT, Eor_Employee_Id INT,
        Work_State VARCHAR(50), G_Gross DECIMAL(20,6),
        Pay_Sheet_Gross DECIMAL(20,6), proration DECIMAL(20,6),
        pay_sheet_fit DECIMAL(20,6), prorated_fit DECIMAL(20,6), {neg}, rownum INT);
    INSERT INTO #rc_gps (Pay_Sheet_Id,Eor_Employee_Id,Work_State,G_Gross,is_negative)
    SELECT Pay_Sheet_Id, Eor_Employee_Id, Work_State, SUM(G_Gross)*{R}, is_negative
    FROM #rc_gd GROUP BY Pay_Sheet_Id, Eor_Employee_Id, Work_State, is_negative;
    UPDATE g SET g.rownum=a.rn FROM #rc_gps g JOIN (
        SELECT Pay_Sheet_Id, Work_State, is_negative,
            ROW_NUMBER() OVER (PARTITION BY Pay_Sheet_Id,is_negative ORDER BY Work_State) AS rn
        FROM #rc_gps) a
    ON a.Pay_Sheet_Id=g.Pay_Sheet_Id AND a.Work_State=g.Work_State AND a.is_negative=g.is_negative;
    UPDATE g SET g.Pay_Sheet_Gross=t.tg FROM #rc_gps g JOIN (
        SELECT Pay_Sheet_Id, is_negative, SUM(G_Gross) AS tg
        FROM #rc_gps GROUP BY Pay_Sheet_Id, is_negative) t
    ON t.Pay_Sheet_Id=g.Pay_Sheet_Id AND t.is_negative=g.is_negative;
    UPDATE g SET g.proration=IIF(ISNULL(Pay_Sheet_Gross,0)=0, 0,
        CONVERT(DECIMAL(20,2),g.G_Gross)/CONVERT(DECIMAL(20,2),Pay_Sheet_Gross)) FROM #rc_gps g;
    DROP TABLE IF EXISTS #rc_fps;
    CREATE TABLE #rc_fps (Pay_Sheet_Id BIGINT, {neg}, fit DECIMAL(20,6));
    INSERT INTO #rc_fps (Pay_Sheet_Id, is_negative, fit)
    SELECT ps.Pay_Sheet_Id, ISNULL(tcha.Is_Negative_Adjustment,0), SUM(tax.Amount*{R})
    {_tax_joins()}
    LEFT JOIN {_DB}.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id=tch.Timecard_Header_Id AND tcha.Is_Deleted=0
    WHERE {tf} AND emp.Employee_Type_Id!=2 AND pt.Tax_Type_Id={FIT} {pye}
    GROUP BY ps.Pay_Sheet_Id, ISNULL(tcha.Is_Negative_Adjustment, 0);
    UPDATE g SET g.pay_sheet_fit=f.fit FROM #rc_gps g
    JOIN #rc_fps f ON f.Pay_Sheet_Id=g.Pay_Sheet_Id AND f.is_negative=g.is_negative;
    UPDATE g SET g.prorated_fit=CONVERT(DECIMAL(20,2),proration*g.pay_sheet_fit) FROM #rc_gps g;
    UPDATE g SET g.prorated_fit=g.prorated_fit-a.diff FROM #rc_gps g JOIN (
        SELECT n.Pay_Sheet_Id, n.is_negative, SUM(n.prorated_fit)-n.pay_sheet_fit AS diff
        FROM #rc_gps o JOIN #rc_gps n ON n.Pay_Sheet_Id=o.Pay_Sheet_Id
            AND n.Work_State=o.Work_State AND n.is_negative=o.is_negative
        GROUP BY n.Pay_Sheet_Id, n.pay_sheet_fit, n.is_negative) a
    ON a.Pay_Sheet_Id=g.Pay_Sheet_Id AND a.is_negative=g.is_negative AND g.rownum=1;
    {_manual_fit_dist_sql(p)}
    SET NOCOUNT OFF;
    SELECT Eor_Employee_Id, State,
        CAST(ROUND(SUM(amount)*100,0) AS INT) AS box22_cents
    FROM (
        SELECT emp.Eor_Employee_Id, pt.State,
            SUM(CASE WHEN pt.Tax_Type_Id={QC} THEN 0.0
                     ELSE tax.Amount*{p.exchange_rate} END) AS amount
        {_tax_joins()}
        WHERE {tf} AND emp.Employee_Type_Id!=2
            AND pt.Tax_Type!='80-000-0000-FIT-000' {pye}
        GROUP BY emp.Eor_Employee_Id, pt.State
        UNION ALL
        SELECT Eor_Employee_Id, Work_State, SUM(ISNULL(prorated_fit,0))
        FROM #rc_gps GROUP BY Eor_Employee_Id, Work_State
        UNION ALL
        {_manual_ded_tax(p)}
        UNION ALL
        SELECT Eor_Employee_Id, State, SUM(fit_cents) / 100.0
        FROM #rc_mfd GROUP BY Eor_Employee_Id, State
    ) combined GROUP BY Eor_Employee_Id, State;
    DROP TABLE IF EXISTS #rc_gd; DROP TABLE IF EXISTS #rc_gps; DROP TABLE IF EXISTS #rc_fps;
    DROP TABLE IF EXISTS #rc_mf; DROP TABLE IF EXISTS #rc_ppit; DROP TABLE IF EXISTS #rc_mfd;"""


def _t4a_box022_sql(p: ScriptParams) -> str:
    """T4A Box 022: CA tax per corporation (QC PIT zeroed)."""
    tf = _TF_T4A.format(year=p.p_year, eor_id=p.p_eor_id)
    return f"""
    SELECT emp.Eor_Loan_Out_Corp_Id,
        CAST(ROUND(SUM(CASE WHEN pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']}
                      THEN 0.0 ELSE tax.Amount * {p.exchange_rate}
                 END) * 100, 0) AS INT) AS box022_cents
    {_tax_joins()}
    JOIN {_DB}.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
    WHERE {tf} AND emp.Employee_Type_Id = 2 {_pye(p.p_year)}
    GROUP BY emp.Eor_Loan_Out_Corp_Id"""


def _rl1_box_e_sql(p: ScriptParams) -> str:
    """RL-1 Box E: QC PIT (Tax_Type_Id 13330) per employee (uses ROUND)."""
    tf = _TF.format(year=p.p_year, eor_id=p.p_eor_id)
    return f"""
    SELECT emp.Eor_Employee_Id,
        CAST(ROUND(SUM(tax.Amount * {p.exchange_rate}) * 100, 0)
             AS INT) AS box_e_cents
    {_tax_joins()}
    WHERE {tf} AND emp.Employee_Type_Id != 2
        AND pt.Tax_Type_Id = {TAX_TYPE_IDS['QC_PIT']} {_pye(p.p_year)}
    GROUP BY emp.Eor_Employee_Id"""


def _execute_recalc(conn, sql: str) -> Dict:
    """Execute recalc query (simple SELECT or batch), return keyed dict."""
    cursor = conn.cursor()
    cursor.execute(sql)
    rows = []
    while True:
        try:
            current = cursor.fetchall()
            if current:
                rows = current
        except Exception:
            pass
        if not cursor.nextset():
            break
    cursor.close()
    return {tuple(row[:-1]): int(row[-1]) for row in rows}


def run_t4_recalc(conn, params: ScriptParams) -> Dict:
    return {"box14": _execute_recalc(conn, _t4_box14_sql(params)),
            "box22": _execute_recalc(conn, _t4_box22_sql(params))}


def run_t4a_recalc(conn, params: ScriptParams) -> Dict:
    return {"box048": _execute_recalc(conn, _t4a_box048_sql(params)),
            "box022": _execute_recalc(conn, _t4a_box022_sql(params))}


def run_rl1_recalc(conn, params: ScriptParams) -> Dict:
    return {"box_a": _execute_recalc(conn, _rl1_box_a_sql(params)),
            "box_e": _execute_recalc(conn, _rl1_box_e_sql(params))}


def get_employee_name_map(conn, eor_id: int) -> Dict:
    """Map Eor_Employee_Id -> (UPPER(Last_Name), UPPER(First_Name))."""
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
    WHERE ig.Eor_Id = {eor_id}""")
    result = {}
    for row in cursor.fetchall():
        result[row[0]] = (row[1].strip(), row[2].strip())
    cursor.close()
    return result
