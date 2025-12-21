--CREATE OR ALTER PROCEDURE CapsPay.usp_fix_state_taxable_w2_mismatch
DECLARE @PayYear INT = 2025;
DECLARE @Pchecknumber INT = NULL;

--AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    ----------------------------------------------------------------
    -- 1) Build base temp table #tmp (timecard-level gross from 3 sources)
    ----------------------------------------------------------------
    DROP TABLE IF EXISTS #tmp;

    SELECT
         a.Invoice_Group_Id,
         a.Check_Number,
         a.Pay_Sheet_Id,
         a.Eor_Employee_Id,
         a.Timecard_Header_Id,
         UPPER(LTRIM(RTRIM(a.Work_State))) AS Work_State,
         a.gross,
         a.Ssn,
         a.Last_Name,
         a.First_Name,
         a.Pay_Date,
         0                                 AS workStateCategory,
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
					 AND tcg.Work_State<> 'PA'
                     AND empadd.Country = 'US'
                     AND ps.Employee_Type_Id <> 2
                     AND ISNULL(pb.Batch_Type, '') = 'CREW'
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
					 AND tcg2.Work_State<> 'PA'
                     AND empadd2.Country = 'US'
                     AND ps2.Employee_Type_Id <> 2
                     AND ISNULL(pb2.Batch_Type, '') = 'CREW'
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
					 AND tcg3.Work_State<> 'PA'
                     AND empadd3.Country = 'US'
                     AND ps3.Employee_Type_Id <> 2
                     AND ISNULL(pb3.Batch_Type, '') = 'CREW'
         ) a;

    ----------------------------------------------------------------
    -- 2) mark single vs multi-state
    ----------------------------------------------------------------
    UPDATE
        t
    SET
        t.workStateCategory = 2
    FROM
        #tmp t
    WHERE
        EXISTS
        (
            SELECT
                1
            FROM
                #tmp x
            WHERE
                x.Pay_Sheet_Id = t.Pay_Sheet_Id
            GROUP BY
                x.Pay_Sheet_Id
            HAVING
                COUNT(DISTINCT x.Work_State) > 1
        );

    UPDATE
        t
    SET
        t.workStateCategory = 1
    FROM
        #tmp t
    WHERE
        EXISTS
        (
            SELECT
                1
            FROM
                #tmp x
            WHERE
                x.Pay_Sheet_Id = t.Pay_Sheet_Id
            GROUP BY
                x.Pay_Sheet_Id
            HAVING
                COUNT(DISTINCT x.Work_State) = 1
        );

    ----------------------------------------------------------------
    -- 3) distinct timecard headers (#tch)
    ----------------------------------------------------------------
    DROP TABLE IF EXISTS #tch;
    SELECT DISTINCT
           Timecard_Header_Id,
           Pay_Sheet_Id
    INTO   #tch
    FROM
           #tmp;

    ----------------------------------------------------------------
    -- 4) SIT rows (#sit)
    ----------------------------------------------------------------
    DROP TABLE IF EXISTS #sit;
    SELECT
            t.Pay_Sheet_Id,
            UPPER(LTRIM(RTRIM(pt.State))) AS State,
            SUM(tax.Amount_Calculated_On) AS Amount_Calculated_On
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
            UPPER(LTRIM(RTRIM(pt.State)));

    ----------------------------------------------------------------
    -- 5) 401k + S125 deductions (exclude ROTH)
    ----------------------------------------------------------------
    DROP TABLE IF EXISTS #401ks125;
    CREATE TABLE #401ks125
        (
            timecard_header_id BIGINT,
            pay_sheet_id       BIGINT,
            amount             DECIMAL(36, 2),
            is_401k            BIT,
            is_s125            BIT
        );

    -- 401k
    INSERT INTO #401ks125
                SELECT
                        t.Timecard_Header_Id,
                        t.Pay_Sheet_Id,
                        SUM(ISNULL(ded.Amount, 0)),
                        1,
                        0
                FROM
                        #tch                          t
                    JOIN
                        CapsPay.Tc_Timecard_Deduction ded
                            ON ded.Timecard_Header_Id = t.Timecard_Header_Id
                               AND ded.Is_Deleted = 0
                    JOIN
                        CapsPay.Pr_Deduction_Type     dt
                            ON dt.Deduction_Type_Id = ded.Deduction_Type_Id
                               AND dt.Is_Deleted = 0
                    JOIN
                        CapsPay.Pr_Deduction_Class    dcla
                            ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                               AND dcla.Is_Deleted = 0
                WHERE
                        dt.Description LIKE '%401%'
                        AND dt.Description NOT LIKE '%LOAN%'
                        AND dt.Description NOT LIKE '%ROTH%'
                        AND ISNULL(ded.Is_Not_Taken, 0) = 0
                        AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
                GROUP BY
                        t.Timecard_Header_Id,
                        t.Pay_Sheet_Id;

    -- S125
    INSERT INTO #401ks125
                SELECT
                        t.Timecard_Header_Id,
                        t.Pay_Sheet_Id,
                        SUM(ISNULL(ded.Amount, 0)),
                        0,
                        1
                FROM
                        #tch                          t
                    JOIN
                        CapsPay.Tc_Timecard_Deduction ded
                            ON ded.Timecard_Header_Id = t.Timecard_Header_Id
                               AND ded.Is_Deleted = 0
                    JOIN
                        CapsPay.Pr_Deduction_Type     dt
                            ON dt.Deduction_Type_Id = ded.Deduction_Type_Id
                               AND dt.Is_Deleted = 0
                    JOIN
                        CapsPay.Pr_Deduction_Class    dcla
                            ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                               AND dcla.Is_Deleted = 0
                WHERE
                        dt.Description NOT LIKE '%401%'
                        AND dt.Description NOT LIKE '%LOAN%'
                        AND dt.Description NOT LIKE '%ROTH%'
                        AND ISNULL(ded.Is_Not_Taken, 0) = 0
                        AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
                GROUP BY
                        t.Timecard_Header_Id,
                        t.Pay_Sheet_Id;

    ----------------------------------------------------------------
    -- 6–8) state wages, proration, deductions (unchanged)
    ----------------------------------------------------------------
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
            s.stateGross,
            t.totalGross,
            CASE
                WHEN t.totalGross = 0
                    THEN
                    0
                ELSE
                    CAST(s.stateGross AS DECIMAL(36, 8)) / NULLIF(CAST(t.totalGross AS DECIMAL(36, 8)), 0)
            END AS pct
    INTO    #proration
    FROM
            #stateWages s
        JOIN
            #totalWages t
                ON t.Pay_Sheet_Id = s.Pay_Sheet_Id;

    DROP TABLE IF EXISTS #deductions_by_ps;
    SELECT
         pay_sheet_id,
         SUM(   CASE
                    WHEN is_401k = 1
                        THEN
                        amount
                    ELSE
                        0
                END
            ) AS amt401k,
         SUM(   CASE
                    WHEN is_s125 = 1
                        THEN
                        amount
                    ELSE
                        0
                END
            ) AS amtS125
    INTO #deductions_by_ps
    FROM
         #401ks125
    GROUP BY
         pay_sheet_id;

    DROP TABLE IF EXISTS #proratedDeductions;
    SELECT
            p.Pay_Sheet_Id,
            p.Work_State,
            ISNULL(d.amt401k, 0) * ISNULL(p.pct, 0) AS prorated401k,
            ISNULL(d.amtS125, 0) * ISNULL(p.pct, 0) AS proratedS125
    INTO    #proratedDeductions
    FROM
            #proration        p
        LEFT JOIN
            #deductions_by_ps d
                ON d.pay_sheet_id = p.Pay_Sheet_Id;

    ----------------------------------------------------------------
    -- FINAL RESULT (includes TOTAL column)
    ----------------------------------------------------------------
    DROP TABLE IF EXISTS #result;
    SELECT  DISTINCT
            CASE
                WHEN t.Eor_Id = 1
                    THEN
                    'CAPS'
                ELSE
                    'PAI'
            END                                             AS eor,
            t.Check_Number,
            t.Last_Name,
            t.First_Name,
            RIGHT(t.Ssn, 4)                                 AS SSN_LAST4,
            t.Ssn,
            t.Pay_Sheet_Id,
            t.Work_State,
            t.Pay_Date,
            CONVERT(DECIMAL(18, 2), st.stateGross)          AS stategrossswages,
            CONVERT(DECIMAL(18, 2), s.Amount_Calculated_On) AS currentstatetaxable,
            CONVERT(   DECIMAL(18, 2), CASE
                                           WHEN s.Amount_Calculated_On = 0
                                               THEN
                                               0
                                           ELSE
                                               F.prorated401k
                                       END
                   )                                        AS total401k,
            CONVERT(   DECIMAL(18, 2), CASE
                                           WHEN s.Amount_Calculated_On = 0
                                               THEN
                                               0
                                           ELSE
                                               F.proratedS125
                                       END
                   )                                        AS totalS125,
            CONVERT(   DECIMAL(18, 2), CASE
                                           WHEN s.Amount_Calculated_On = 0
                                               THEN
                                               0
                                           ELSE
                       (F.prorated401k + F.proratedS125)
                                       END
                   )                                        AS total_deductions, -- *** NEW TOTAL COLUMN ***
            CONVERT(   DECIMAL(18, 2), CASE
                                           WHEN s.Amount_Calculated_On = 0
                                               THEN
                                               0
                                           ELSE
                                               st.stateGross - (F.prorated401k + F.proratedS125)
                                       END
                   )                                        AS correctedstatetaxable,
            CASE
                WHEN t.workStateCategory = 1
                    THEN
                    'Single'
                WHEN t.workStateCategory = 2
                    THEN
                    'multiple'
            END                                             AS Category
    INTO    #result
    FROM
            #tmp                t
        JOIN
            #stateWages         st
                ON st.Pay_Sheet_Id = t.Pay_Sheet_Id
                   AND st.Work_State = t.Work_State
        JOIN
            #sit                s
                ON s.Pay_Sheet_Id = t.Pay_Sheet_Id
                   AND s.State = t.Work_State
        LEFT JOIN
            #proratedDeductions F
                ON F.Pay_Sheet_Id = t.Pay_Sheet_Id
                   AND F.Work_State = t.Work_State
    WHERE
            s.Amount_Calculated_On > 0
            AND CONVERT(DECIMAL(18, 2), s.Amount_Calculated_On) != (st.stateGross - (F.prorated401k + F.proratedS125));

    SELECT
        eor,
        Check_Number,
        Last_Name,
        First_Name,
        SSN_LAST4,
        Ssn,
        Pay_Sheet_Id,
        Work_State,
        Pay_Date,
        stategrossswages,
        currentstatetaxable,
        total401k,
        totalS125,
        total_deductions,
        correctedstatetaxable,
        Category
    FROM
        #result
    WHERE
        correctedstatetaxable > 0;

END;
