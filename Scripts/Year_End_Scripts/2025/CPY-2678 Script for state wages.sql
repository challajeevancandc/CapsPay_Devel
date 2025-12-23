
--CREATE OR ALTER PROCEDURE CapsPay.usp_fix_state_taxable_w2_mismatch
DECLARE @PayYear INT = 2025;
DECLARE @Pchecknumber INT = 607752501;
--AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    /*************************************************************
      CONSTANTS
    *************************************************************/
    DECLARE @NoIncomeStates TABLE (State CHAR(2));
    INSERT INTO @NoIncomeStates (State)
    VALUES ('AK'),('FL'),('NV'),('NH'),('SD'),('TN'),('TX'),('WA'),('WY');

    /*************************************************************
      1) BASE DATA – NON-PA RESIDENTS
         (CREW + Adjustment included per business decision)
    *************************************************************/
    DROP TABLE IF EXISTS #tmp;

    SELECT
        ig.Invoice_Group_Id,
        ps.Check_Number,
        ps.Pay_Sheet_Id,
        empadd.Eor_Employee_Id,
        tch.Timecard_Header_Id,
        UPPER(LTRIM(RTRIM(tcg.Work_State))) AS Work_State,
        tcg.G_Gross AS gross,
        ps.Ssn,
        ps.Last_Name,
        ps.First_Name,
        ps.Pay_Date,
        0 AS workStateCategory,
        ig.Eor_Id
    INTO #tmp
    FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
       AND ps.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Address empadd
        ON empadd.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
       AND empadd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
       AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
       AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
       AND pb.Is_Deleted = 0
    WHERE
        YEAR(ig.Pay_Date) = @PayYear
        AND ig.Is_Sent_To_Accounting = 1
        AND tcg.Is_Taxable = 1
        AND (@Pchecknumber IS NULL OR ps.Check_Number = @Pchecknumber)
        AND empadd.State <> 'PA'
        AND empadd.Country = 'US'
        AND ps.Employee_Type_Id <> 2
        AND ISNULL(pb.Batch_Type,'') IN ('CREW','Adjustment')
        AND ps.Check_Number IS NOT NULL;

    /*************************************************************
      2) SINGLE VS MULTI-STATE
    *************************************************************/
    UPDATE t
    SET workStateCategory = CASE WHEN x.cnt > 1 THEN 2 ELSE 1 END
    FROM #tmp t
    JOIN (
        SELECT Pay_Sheet_Id, COUNT(DISTINCT Work_State) cnt
        FROM #tmp
        GROUP BY Pay_Sheet_Id
    ) x ON x.Pay_Sheet_Id = t.Pay_Sheet_Id;

    /*************************************************************
      3) DISTINCT TIMECARDS
    *************************************************************/
    DROP TABLE IF EXISTS #tch;
    SELECT DISTINCT Timecard_Header_Id, Pay_Sheet_Id
    INTO #tch
    FROM #tmp;

    /*************************************************************
      4) STATE TAXABLE (SIT)
    *************************************************************/
    DROP TABLE IF EXISTS #sit;
    SELECT
        t.Pay_Sheet_Id,
        pt.State,
        SUM(tax.Amount_Calculated_On) AS StateTaxable
    INTO #sit
    FROM #tch t
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = t.Timecard_Header_Id
       AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id
    WHERE pt.Tax_Type LIKE '%-SIT-%'
      AND pt.Tax_Type NOT LIKE '%-SIT-CORP%'
    GROUP BY t.Pay_Sheet_Id, pt.State;

    /*************************************************************
      5) FEDERAL TAXABLE (FIT)
    *************************************************************/
    DROP TABLE IF EXISTS #fit;
    SELECT
        t.Pay_Sheet_Id,
        SUM(tax.Amount_Calculated_On) AS FederalTaxable
    INTO #fit
    FROM #tch t
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = t.Timecard_Header_Id
       AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id
    WHERE pt.Tax_Type LIKE '%-FIT-%'
    GROUP BY t.Pay_Sheet_Id;

    /*************************************************************
      6) PRE-TAX DEDUCTIONS (401K + 125)
         Guards preserved
    *************************************************************/
    DROP TABLE IF EXISTS #pretax;
    SELECT
        t.Timecard_Header_Id,
        t.Pay_Sheet_Id,
        SUM(CASE WHEN dt.Description LIKE '%401%' THEN ded.Amount ELSE 0 END) AS amt401k,
        SUM(CASE WHEN dt.Description NOT LIKE '%401%' THEN ded.Amount ELSE 0 END) AS amt125,
        MAX(CAST(ISNULL(ded.Is_Zero_Net,0) AS INT)) AS ZeroNet
    INTO #pretax
    FROM #tch t
    JOIN CapsPay.Tc_Timecard_Deduction ded
        ON ded.Timecard_Header_Id = t.Timecard_Header_Id
       AND ded.Is_Deleted = 0
    JOIN CapsPay.Pr_Deduction_Type dt
        ON dt.Deduction_Type_Id = ded.Deduction_Type_Id
       AND dt.Description NOT LIKE '%ROTH%'
       AND dt.Description NOT LIKE '%LOAN%'
    JOIN CapsPay.Pr_Deduction_Class dcla
        ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
    WHERE
        ISNULL(ded.Is_Not_Taken,0) = 0
        AND ISNULL(dcla.Symmetry_Tax_Id,0) > 0
    GROUP BY
        t.Timecard_Header_Id,
        t.Pay_Sheet_Id;

    /*************************************************************
      7) STATE GROSS + PRORATION
    *************************************************************/
    DROP TABLE IF EXISTS #stateWages;
    SELECT Pay_Sheet_Id, Work_State, SUM(gross) AS stateGross
    INTO #stateWages
    FROM #tmp
    GROUP BY Pay_Sheet_Id, Work_State;

    DROP TABLE IF EXISTS #totalWages;
    SELECT Pay_Sheet_Id, SUM(stateGross) AS totalGross
    INTO #totalWages
    FROM #stateWages
    GROUP BY Pay_Sheet_Id;

    DROP TABLE IF EXISTS #proration;
    SELECT
        s.Pay_Sheet_Id,
        s.Work_State,
        s.stateGross,
        CAST(s.stateGross AS DECIMAL(18,8))
        / NULLIF(CAST(t.totalGross AS DECIMAL(18,8)),0) AS pct
    INTO #proration
    FROM #stateWages s
    JOIN #totalWages t
        ON t.Pay_Sheet_Id = s.Pay_Sheet_Id;

    /*************************************************************
      8) PRORATED PRE-TAX (MULTI-STATE SAFE)
    *************************************************************/
    DROP TABLE IF EXISTS #alloc;
    SELECT
        p.Pay_Sheet_Id,
        p.Work_State,
        pr.amt401k * p.pct AS alloc401k,
        pr.amt125  * p.pct AS alloc125
    INTO #alloc
    FROM #proration p
    JOIN (
        SELECT Pay_Sheet_Id, SUM(amt401k) amt401k, SUM(amt125) amt125
        FROM #pretax
        GROUP BY Pay_Sheet_Id
    ) pr ON pr.Pay_Sheet_Id = p.Pay_Sheet_Id;

    /*************************************************************
      9) FINAL OUTPUT
         – Double-deduction guard
         – Federal zero-net logic
    *************************************************************/
    SELECT DISTINCT
        CASE WHEN t.Eor_Id = 1 THEN 'CAPS' ELSE 'PAI' END AS eor,
        t.Check_Number,
        t.Pay_Sheet_Id,
        RIGHT(t.Ssn,4) AS SSN_LAST4,
		t.Ssn,
        t.Last_Name,
        t.First_Name,
        t.Work_State,

        sw.stateGross,
        s.StateTaxable AS current_state_taxable,
        f.FederalTaxable AS current_federal_taxable,
		(a.alloc401k + a.alloc125),
		s.StateTaxable,
        a.alloc401k AS allocated_401k,
        a.alloc125  AS allocated_125,
        (a.alloc401k + a.alloc125) AS total_pretax,

        /* STATE – do NOT double deduct */
        CASE
            WHEN s.StateTaxable = sw.stateGross - (a.alloc401k + a.alloc125)
                THEN s.StateTaxable
            WHEN f.FederalTaxable = 0
             AND (a.alloc401k + a.alloc125) > sw.stateGross
                THEN 0
            ELSE s.StateTaxable - (a.alloc401k + a.alloc125)
        END AS corrected_state_taxable,

        /* FEDERAL – zero net only */
        CASE
            WHEN t.workStateCategory = 1 AND p.ZeroNet = 1
                THEN IIF( f.FederalTaxable - (a.alloc401k + a.alloc125)<=0,0.00,f.FederalTaxable - (a.alloc401k + a.alloc125))

            ELSE f.FederalTaxable
        END AS corrected_federal_taxable,
        CASE
            WHEN t.workStateCategory = 1 THEN 'Single'
            WHEN t.workStateCategory = 2 THEN 'Multiple'
        END AS Category

    FROM #tmp t
    JOIN #stateWages sw
        ON sw.Pay_Sheet_Id = t.Pay_Sheet_Id
       AND sw.Work_State = t.Work_State
    JOIN #sit s
        ON s.Pay_Sheet_Id = t.Pay_Sheet_Id
       AND s.State = t.Work_State
    JOIN #fit f
        ON f.Pay_Sheet_Id = t.Pay_Sheet_Id
    JOIN #pretax p
        ON p.Pay_Sheet_Id = t.Pay_Sheet_Id
       AND p.Timecard_Header_Id = t.Timecard_Header_Id
    JOIN #alloc a
        ON a.Pay_Sheet_Id = t.Pay_Sheet_Id
       AND a.Work_State = t.Work_State

    /* TRUE MISMATCHES ONLY */
    WHERE s.StateTaxable <>
          (sw.stateGross - (a.alloc401k + a.alloc125));

END;
GO
