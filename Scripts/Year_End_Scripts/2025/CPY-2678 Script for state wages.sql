--CREATE OR ALTER PROCEDURE CapsPay.usp_fix_state_taxable_w2_mismatch
DECLARE @PayYear INT = 2025;
DECLARE @Pchecknumber INT = NULL;
--AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    ------------------------------------------------------------
    -- CONSTANTS
    ------------------------------------------------------------
    DECLARE @NoIncomeStates TABLE
        (
            State CHAR(2)
        );
    INSERT INTO @NoIncomeStates
        (
            State
        )
    VALUES
        (
            'AK'
        ),
        (
            'FL'
        ),
        (
            'NV'
        ),
        (
            'NH'
        ),
        (
            'SD'
        ),
        (
            'TN'
        ),
        (
            'TX'
        ),
        (
            'WA'
        ),
        (
            'WY'
        );

    ------------------------------------------------------------
    -- 1) BASE DATA (NON-PA RESIDENTS, NON-ADJUSTMENTS)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #tmp;

    SELECT
         a.Invoice_Group_Id,
         a.Check_Number,
         a.Pay_Sheet_Id,
         a.Eor_Employee_Id,
         a.Timecard_Header_Id,
         a.Work_State AS Work_State,
         a.gross,
         a.Ssn,
         a.Last_Name,
         a.First_Name,
         a.Pay_Date,
         0            AS workStateCategory,
         a.Eor_Id
    INTO #tmp
    FROM
         (
             /* TIME CARD GROSS */
             SELECT
                     ig.Invoice_Group_Id,
                     ps.Check_Number,
                     ps.Pay_Sheet_Id,
                     empadd.Eor_Employee_Id,
                     tch.Timecard_Header_Id,
                     tcg.Work_State,
                     tcg.G_Gross AS gross,
                     ps.Ssn,
                     ps.Last_Name,
                     ps.First_Name,
                     ps.Pay_Date,
                     ig.Eor_Id
             FROM
                     CapsPay.Pr_Invoice_Group        ig
                 JOIN
                     CapsPay.Ps_Pay_Sheet            ps
                         ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                            AND ps.Is_Deleted = 0
                 JOIN
                     CapsPay.Eo_Eor_Employee_Address empadd
                         ON empadd.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
                            AND empadd.Is_Deleted = 0
                 JOIN
                     CapsPay.Tc_Timecard_Header      tch
                         ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                            AND tch.Is_Deleted = 0
                 JOIN
                     CapsPay.Tc_Timecard_Gross       tcg
                         ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                            AND tcg.Is_Deleted = 0
                 JOIN
                     CapsPay.Pa_Batch                pb
                         ON pb.Batch_Id = tch.Batch_Id
                            AND pb.Is_Deleted = 0
             WHERE
                     YEAR(ig.Pay_Date) = @PayYear
                     AND ig.Is_Sent_To_Accounting = 1
                     AND tcg.Is_Taxable = 1
                     AND
                         (
                             @Pchecknumber IS NULL
                             OR ps.Check_Number = @Pchecknumber
                         )
                     AND empadd.State <> 'PA'
                     AND tcg.Work_State <> 'PA'
                     AND empadd.Country = 'US'
                     AND ps.Employee_Type_Id <> 2
                     AND ISNULL(pb.Batch_Type, '') IN (
                                                          'Adjustment', 'CREW'
                                                      )
                     AND ps.Check_Number IS NOT NULL
             UNION ALL
             /* EXPENSE */
             SELECT
                     ig2.Invoice_Group_Id,
                     ps2.Check_Number,
                     ps2.Pay_Sheet_Id,
                     empadd2.Eor_Employee_Id,
                     tch2.Timecard_Header_Id,
                     tcg2.Work_State,
                     tcg2.Expense_Amount AS gross,
                     ps2.Ssn,
                     ps2.Last_Name,
                     ps2.First_Name,
                     ps2.Pay_Date,
                     ig2.Eor_Id
             FROM
                     CapsPay.Pr_Invoice_Group        ig2
                 JOIN
                     CapsPay.Ps_Pay_Sheet            ps2
                         ON ps2.Invoice_Group_Id = ig2.Invoice_Group_Id
                            AND ps2.Is_Deleted = 0
                 JOIN
                     CapsPay.Eo_Eor_Employee_Address empadd2
                         ON empadd2.Eor_Employee_Address_Id = ps2.Eor_Employee_Address_Res_Id
                            AND empadd2.Is_Deleted = 0
                 JOIN
                     CapsPay.Tc_Timecard_Header      tch2
                         ON tch2.Pay_Sheet_Id = ps2.Pay_Sheet_Id
                            AND tch2.Is_Deleted = 0
                 JOIN
                     CapsPay.Tc_Expense              tcg2
                         ON tcg2.Timecard_Header_Id = tch2.Timecard_Header_Id
                            AND tcg2.Is_Deleted = 0
                 JOIN
                     CapsPay.Pa_Batch                pb2
                         ON pb2.Batch_Id = tch2.Batch_Id
                            AND pb2.Is_Deleted = 0
             WHERE
                     YEAR(ig2.Pay_Date) = @PayYear
                     AND ig2.Is_Sent_To_Accounting = 1
                     AND tcg2.Is_Taxable = 1
                     AND
                         (
                             @Pchecknumber IS NULL
                             OR ps2.Check_Number = @Pchecknumber
                         )
                     AND empadd2.State <> 'PA'
                     AND tcg2.Work_State <> 'PA'
                     AND empadd2.Country = 'US'
                     AND ps2.Employee_Type_Id <> 2
                     AND ISNULL(pb2.Batch_Type, '') IN (
                                                           'Adjustment', 'CREW'
                                                       )
                     AND ps2.Check_Number IS NOT NULL
             UNION ALL
             /* OTHER PAY */
             SELECT
                     ig3.Invoice_Group_Id,
                     ps3.Check_Number,
                     ps3.Pay_Sheet_Id,
                     empadd3.Eor_Employee_Id,
                     tch3.Timecard_Header_Id,
                     tcg3.Work_State,
                     tcg3.Other_Pay_Total_Gross AS gross,
                     ps3.Ssn,
                     ps3.Last_Name,
                     ps3.First_Name,
                     ps3.Pay_Date,
                     ig3.Eor_Id
             FROM
                     CapsPay.Pr_Invoice_Group        ig3
                 JOIN
                     CapsPay.Ps_Pay_Sheet            ps3
                         ON ps3.Invoice_Group_Id = ig3.Invoice_Group_Id
                            AND ps3.Is_Deleted = 0
                 JOIN
                     CapsPay.Eo_Eor_Employee_Address empadd3
                         ON empadd3.Eor_Employee_Address_Id = ps3.Eor_Employee_Address_Res_Id
                            AND empadd3.Is_Deleted = 0
                 JOIN
                     CapsPay.Tc_Timecard_Header      tch3
                         ON tch3.Pay_Sheet_Id = ps3.Pay_Sheet_Id
                            AND tch3.Is_Deleted = 0
                 JOIN
                     CapsPay.Tc_Other_Pay            tcg3
                         ON tcg3.Timecard_Header_Id = tch3.Timecard_Header_Id
                            AND tcg3.Is_Deleted = 0
                 JOIN
                     CapsPay.Pa_Batch                pb3
                         ON pb3.Batch_Id = tch3.Batch_Id
                            AND pb3.Is_Deleted = 0
             WHERE
                     YEAR(ig3.Pay_Date) = @PayYear
                     AND ig3.Is_Sent_To_Accounting = 1
                     AND tcg3.Is_Taxable = 1
                     AND
                         (
                             @Pchecknumber IS NULL
                             OR ps3.Check_Number = @Pchecknumber
                         )
                     AND empadd3.State <> 'PA'
                     AND tcg3.Work_State <> 'PA'
                     AND empadd3.Country = 'US'
                     AND ps3.Employee_Type_Id <> 2
                     AND ISNULL(pb3.Batch_Type, '') IN (
                                                           'Adjustment', 'CREW'
                                                       )
                     AND ps3.Check_Number IS NOT NULL
         ) a;


    ------------------------------------------------------------
    -- 2) SINGLE VS MULTI STATE
    ------------------------------------------------------------
    UPDATE
            t
    SET
            workStateCategory = CASE
                                    WHEN c.cnt > 1
                                        THEN
                                        2
                                    ELSE
                                        1
                                END
    FROM
            #tmp t
        JOIN
            (
                SELECT
                    Pay_Sheet_Id,
                    COUNT(DISTINCT Work_State) cnt
                FROM
                    #tmp
                GROUP BY
                    Pay_Sheet_Id
            )    c
                ON c.Pay_Sheet_Id = t.Pay_Sheet_Id;

    ------------------------------------------------------------
    -- 3) DISTINCT TIME CARDS
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #tch;
    SELECT DISTINCT
           Timecard_Header_Id,
           Pay_Sheet_Id
    INTO   #tch
    FROM
           #tmp;

    ------------------------------------------------------------
    -- 4) STATE TAXABLE (SIT)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #sit;
    SELECT
            t.Pay_Sheet_Id,
            pt.State                      AS State,
            SUM(tax.Amount_Calculated_On) AS StateTaxable
    INTO    #sit
    FROM
            #tch                t
        JOIN
            CapsPay.Ps_Eor_Tax  tax
                ON tax.Timecard_Header_Id = t.Timecard_Header_Id
                   AND tax.Is_Deleted = 0
        JOIN
            CapsPay.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = tax.Tax_Type_Id
                   AND pt.Is_Deleted = 0
    WHERE
            pt.Tax_Type LIKE '%-SIT-%'
            AND pt.Tax_Type NOT LIKE '%-SIT-CORP%'
    GROUP BY
            t.Pay_Sheet_Id,
            pt.State;

    ------------------------------------------------------------
    -- 5) FEDERAL TAXABLE (FIT)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #fit;
    SELECT
            t.Pay_Sheet_Id,
            SUM(tax.Amount_Calculated_On) AS FederalTaxable
    INTO    #fit
    FROM
            #tch                t
        JOIN
            CapsPay.Ps_Eor_Tax  tax
                ON tax.Timecard_Header_Id = t.Timecard_Header_Id
                   AND tax.Is_Deleted = 0
        JOIN
            CapsPay.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = tax.Tax_Type_Id
    WHERE
            pt.Tax_Type LIKE '%-FIT-%'
    GROUP BY
            t.Pay_Sheet_Id;

    ------------------------------------------------------------
    -- 6) PRE-TAX DEDUCTIONS (ORIGINAL GUARDS PRESERVED)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #pretax;

    SELECT
            t.Timecard_Header_Id,
            t.Pay_Sheet_Id,
            SUM(   CASE
                       WHEN dt.Description LIKE '%401%'
                           THEN
                           ded.Amount
                       ELSE
                           0
                   END
               )                       AS amt401k,
            SUM(   CASE
                       WHEN dt.Description NOT LIKE '%401%'
                           THEN
                           ded.Amount
                       ELSE
                           0
                   END
               )                       AS amt125,
            ISNULL(ded.Is_Zero_Net, 0) AS ZeroNet
    INTO    #pretax
    FROM
            #tch                          t
        JOIN
            CapsPay.Tc_Timecard_Deduction ded
                ON ded.Timecard_Header_Id = t.Timecard_Header_Id
                   AND ded.Is_Deleted = 0
        JOIN
            CapsPay.Pr_Deduction_Type     dt
                ON dt.Deduction_Type_Id = ded.Deduction_Type_Id
                   AND dt.Description NOT LIKE '%ROTH%'
                   AND dt.Description NOT LIKE '%LOAN%'
        JOIN
            CapsPay.Pr_Deduction_Class    dcla
                ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                   AND dcla.Is_Deleted = 0
    WHERE
            ISNULL(ded.Is_Not_Taken, 0) = 0
            AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
    GROUP BY
            t.Timecard_Header_Id,
            t.Pay_Sheet_Id,
            ded.Is_Zero_Net;

    ------------------------------------------------------------
    -- 7) STATE WAGES + PRORATION
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #stateWages;
    SELECT
         Pay_Sheet_Id,
         Work_State,
         SUM(gross) AS stateGross
    INTO #stateWages
    FROM
         #tmp
    GROUP BY
         Pay_Sheet_Id,
         Work_State;

    DROP TABLE IF EXISTS #totalWages;
    SELECT
         Pay_Sheet_Id,
         SUM(stateGross) AS totalGross
    INTO #totalWages
    FROM
         #stateWages
    GROUP BY
         Pay_Sheet_Id;

    DROP TABLE IF EXISTS #proration;
    SELECT
            s.Pay_Sheet_Id,
            s.Work_State,
            CAST(s.stateGross AS DECIMAL(18, 8)) / NULLIF(CAST(t.totalGross AS DECIMAL(18, 8)), 0) AS pct
    INTO    #proration
    FROM
            #stateWages s
        JOIN
            #totalWages t
                ON t.Pay_Sheet_Id = s.Pay_Sheet_Id;

    ------------------------------------------------------------
    -- 8) PRORATED PRE-TAX
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #alloc;
    SELECT
            p.Pay_Sheet_Id,
            p.Work_State,
            pr.amt401k * p.pct AS alloc401k,
            pr.amt125 * p.pct  AS alloc125
    INTO    #alloc
    FROM
            #proration p
        JOIN
            (
                SELECT
                    Pay_Sheet_Id,
                    SUM(amt401k) amt401k,
                    SUM(amt125)  amt125
                FROM
                    #pretax
                GROUP BY
                    Pay_Sheet_Id
            )          pr
                ON pr.Pay_Sheet_Id = p.Pay_Sheet_Id;

    ------------------------------------------------------------
    -- 9) APPLY STATE RULES
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #finalAlloc;
    SELECT
         a.Pay_Sheet_Id,
         a.Work_State,
         CASE
             WHEN a.Work_State = 'PA'
                 THEN
                 0
             WHEN EXISTS
                      (
                          SELECT
                              1
                          FROM
                              @NoIncomeStates n
                          WHERE
                              n.State = a.Work_State
                      )
                 THEN
                 0
             ELSE
                 a.alloc401k
         END AS final401k,
         CASE
             WHEN a.Work_State = 'PA'
                 THEN
                 0
             WHEN EXISTS
                      (
                          SELECT
                              1
                          FROM
                              @NoIncomeStates n
                          WHERE
                              n.State = a.Work_State
                      )
                 THEN
                 0
             ELSE
                 a.alloc125
         END AS final125
    INTO #finalAlloc
    FROM
         #alloc a;

    ------------------------------------------------------------
    -- 10) FINAL OUTPUT
    ------------------------------------------------------------
    SELECT  DISTINCT
            CASE
                WHEN t.Eor_Id = 1
                    THEN
                    'CAPS'
                ELSE
                    'PAI'
            END            AS eor,
            t.Check_Number,
            t.Pay_Sheet_Id,
            t.Ssn,
            t.Last_Name,
            t.First_Name,
            t.Work_State,
            s.StateTaxable AS current_state_taxable,
            CASE
                WHEN f.FederalTaxable = 0
                     AND (fa.final401k + fa.final125) > s.StateTaxable
                    THEN
                    0
                ELSE
                    s.StateTaxable - (fa.final401k + fa.final125)
            END            AS corrected_state_taxable,
            CASE
                WHEN t.workStateCategory = 1
                     AND p.ZeroNet = 1
                    THEN
                    f.FederalTaxable - (fa.final401k + fa.final125)
                ELSE
                    f.FederalTaxable
            END            AS corrected_federal_taxable,
            p.amt401k      AS allocated_401k,
            p.amt125       AS allocated_125,
            CASE
                WHEN t.workStateCategory = 1
                    THEN
                    'Single'
                WHEN t.workStateCategory = 2
                    THEN
                    'Multiple'
            END            AS Category
    FROM
            #tmp        t
        JOIN
            #sit        s
                ON s.Pay_Sheet_Id = t.Pay_Sheet_Id
                   AND s.State = t.Work_State
        JOIN
            #finalAlloc fa
                ON fa.Pay_Sheet_Id = t.Pay_Sheet_Id
                   AND fa.Work_State = t.Work_State
        JOIN
            #fit        f
                ON f.Pay_Sheet_Id = t.Pay_Sheet_Id
        JOIN
            #pretax     p
                ON p.Pay_Sheet_Id = t.Pay_Sheet_Id
                   AND p.Timecard_Header_Id = t.Timecard_Header_Id
    WHERE
            s.StateTaxable <> CASE
                                  WHEN f.FederalTaxable = 0
                                       AND (fa.final401k + fa.final125) > s.StateTaxable
                                      THEN
                                      0
                                  ELSE
                                      s.StateTaxable - (fa.final401k + fa.final125)
                              END;

END;
GO
