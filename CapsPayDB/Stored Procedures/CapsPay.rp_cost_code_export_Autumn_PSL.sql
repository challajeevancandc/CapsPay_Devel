SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO


--exec [CapsPay].[rp_cost_code_export_Autumn_PSL] 1001276009,NULL,NULL,NULL,1


CREATE PROCEDURE [CapsPay].[rp_cost_code_export_Autumn_PSL]
    @P_Invoice_From VARCHAR(50),
    @P_Invoice_To VARCHAR(50),
    @P_RptFmt VARCHAR(50),
    @P_User_Id BIGINT,
    @P_Eor BIGINT
AS
sproc:
BEGIN
    --DECLARE @P_Invoice_From VARCHAR(50) = 1001276083,
    --        @P_Invoice_To VARCHAR(50) = 1001276083,
    --        @P_RptFmt VARCHAR(50),
    --        @P_User_Id BIGINT,
    --        @P_Eor BIGINT;
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp_keys;
    SELECT DISTINCT
           cl.Client_Id,
           cl.Am_Customer_Num,
           cl.Client_Name,
           proj.Job_Number,
           proj.Proj_Name,
           inv.Invoice_Num,
           ig.Pay_Date,
           ps.Eor_Employee_Id,
           ps.Ssn,
           ps.Last_Name,
           ps.First_Name,
           ps.Middle_Initial,
           ig.Eor_Id,
           proj.Project_Id
    INTO #tmp_keys
    FROM CapsPay.Pr_Invoice inv
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE inv.Invoice_Num = @P_Invoice_From
          AND inv.Is_Deleted = 0;

    DROP TABLE IF EXISTS #timecards;
    CREATE TABLE #timecards
    (
        Timecard_Header_Id BIGINT,
        Eor_Employee_Id INT
    );

    INSERT INTO #timecards
    (
        Timecard_Header_Id,
        Eor_Employee_Id
    )
    SELECT DISTINCT
           tch.Timecard_Header_Id,
           tch.Eor_Employee_Id
    FROM CapsPay.Pr_Invoice inv
        JOIN CapsPay.Pa_Batch pb
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
    WHERE inv.Invoice_Num = @P_Invoice_From
          AND inv.Is_Deleted = 0;

    DROP TABLE IF EXISTS #amount;
    CREATE TABLE #amount
    (
        [Timecard_Header_Id] BIGINT,
        [Tk1_Val] VARCHAR(20),
        [Schedule_Occupation_Id] INT,
        [Work_Start_Date] DATE,
        [Work_End_Date] DATE,
        [Pay_Type_Code] VARCHAR(50),
        [Amount] DECIMAL(20, 6),
        [primary_Id] BIGINT,
        [sort_order] [TINYINT] NULL
    );

    DROP TABLE IF EXISTS #laborclearing;
    CREATE TABLE #laborclearing
    (
        --[Timecard_Header_Id] BIGINT,
        [Tk1_Val] VARCHAR(20),
        [date] VARCHAR(100),
        [Pay_Type_Code] VARCHAR(50),
        [Amount] DECIMAL(20, 6),
        [sort_order] INT
    --Eor_Employee_Id INT
    );

    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           tcg.Tk1_Val,
           tcg.Schedule_Occupation_Id,
           tcg.Work_Start_Date,
           tcg.Work_End_Date,
           tcg.Pay_Type_Code,
           tcg.G_Gross,
           tcg.Timecard_Gross_Id,
           1 AS sort_order
    FROM #timecards t
        JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
               AND tcg.Is_Deleted = 0;

    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           tce.Tk1_Val,
           tce.Schedule_Occupation_Id,
           tce.Expense_Date,
           tce.Expense_Date,
           pt.Pay_Type,
           tce.Expense_Amount,
           tce.Timecard_Expense_Id,
           2 AS sort_order
    FROM #timecards t
        JOIN CapsPay.vw_Tc_Expense tce
            ON tce.Timecard_Header_Id = t.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tce.Pay_Type_Id
               AND pt.Is_Deleted = 0;


    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           tco.Tk1_Val,
           tco.Schedule_Occupation_Id,
           tco.Other_Pay_Date,
           tco.Other_Pay_Date,
           pt.Pay_Type,
           tco.Other_Pay_Total_Gross,
           tco.Timecard_Other_Pay_Id,
           3 AS sort_order
    FROM #timecards t
        JOIN CapsPay.vw_Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = t.Timecard_Header_Id
               AND tco.Is_Deleted = 0
        JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tco.Pay_Type_Id;



    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           ISNULL(tcf.Tk1_Val_Fringe, tcf.Tk1_Val) AS Tk1_Val,
           --cgo.Tk1_Val,
           tcf.Schedule_Occupation_Id,
           tcd.G_Date,
           tcd.G_Date,
           coh.Overhead_Type,
           tcf.Fringe_Amount,
           tcf.Tc_Fringe_Id,
           4 AS sort_order
    FROM #timecards t
        JOIN CapsPay.Tc_Fringe tcf
            ON tcf.Timecard_Header_Id = t.Timecard_Header_Id
               AND tcf.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Day tcd
            ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
               AND tcd.Is_Deleted = 0
        JOIN CapsPay.Fr_Fringe_Line frl
            ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
               AND frl.Is_Deleted = 0
        JOIN CapsPay.Fr_Fringe_Type frt
            ON frt.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
               AND frt.Is_Deleted = 0
        INNER JOIN #tmp_keys
            ON #tmp_keys.Eor_Employee_Id = t.Eor_Employee_Id
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = #tmp_keys.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = #tmp_keys.Client_Id
        INNER JOIN CapsPay.Cc_Overhead_Type coh
            ON coh.Eor_Id = cl.Eor_Id
               AND coh.Overhead_Type IN ( 'FRINGE', 'PEN', 'OTHER' )
               AND coh.Is_Deleted = 0
        JOIN CapsPay.Cc_Cost_Group_Overhead cgo
            ON cgo.Eor_Id = cl.Eor_Id
               AND cgo.Cost_Group_Id = COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)
               AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
               AND cgo.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cgd.Cost_Group_Id = cgo.Cost_Group_Id
               AND cgo.Cat_Type_Id = cgd.Cat_Type_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cl.Eor_Id = cc.Eor_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = ISNULL(tcf.Tk1_Val, '')
               AND cc.Cost_Code_Id = cgd.Cost_Code_Id
    WHERE tcf.Is_Deleted = 0
          AND ISNULL(tcf.Fringe_Amount, 0) != 0;



    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           ISNULL(billing.Tk1_Val_Fringe, billing.Tk1_Val) AS Tk1_Val,
           --cgo.Tk1_Val,
           billing.Schedule_Occupation_Id,
           billing.Work_Date,
           billing.Work_Date,
           coh.Overhead_Type,
           billing.Amount,
           billing.Timecard_Billing_Tax_Id,
           5 AS sort_order
    FROM #timecards t
        JOIN CapsPay.Tc_Timecard_Billing_Tax billing
            ON billing.Timecard_Header_Id = t.Timecard_Header_Id
               AND billing.Is_Deleted = 0
        INNER JOIN #tmp_keys
            ON #tmp_keys.Eor_Employee_Id = t.Eor_Employee_Id
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = #tmp_keys.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = #tmp_keys.Client_Id
        LEFT OUTER JOIN CapsPay.Pr_Tax_Type tt
            ON billing.Tax_Type_Id = tt.Tax_Type_Id
        INNER JOIN CapsPay.Cc_Overhead_Type coh
            ON coh.Eor_Id = cl.Eor_Id
               AND coh.Overhead_Type = COALESCE(tt.Overhead_Type, 'other')
               --OR (tcb.line_type = 'W'
               --    AND coh.overhead_type = 'WC')
               --OR (tcb.line_type IN ('F', 'R')
               --    AND coh.overhead_type = 'HAND')
               --OR (tcb.line_type = 'D'
               --    AND coh.overhead_type = 'OTHER'))
               AND coh.Is_Deleted = 0
        JOIN CapsPay.Cc_Cost_Group_Overhead cgo
            ON cgo.Eor_Id = cl.Eor_Id
               AND cgo.Cost_Group_Id = COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)
               AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
               AND cgo.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cl.Eor_Id = cc.Eor_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = COALESCE(billing.Tk1_Val, '')
    WHERE billing.Is_Deleted = 0
          AND ISNULL(billing.Amount, 0) != 0;







    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           ISNULL(ded.Tk1_Val_Fringe, ded.Tk1_Val) AS Tk1_Val,
           ded.Schedule_Occupation_Id,
           ded.Work_Date,
           ded.Work_Date,
           coh.Overhead_Type,
           ded.Amount,
           ded.Timecard_Billing_Deduction_Id,
           6 AS sort_order
    FROM #timecards t
        JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
            ON ded.Timecard_Header_Id = t.Timecard_Header_Id
               AND ded.Is_Deleted = 0
        INNER JOIN #tmp_keys
            ON #tmp_keys.Eor_Employee_Id = t.Eor_Employee_Id
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = #tmp_keys.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = #tmp_keys.Client_Id
        INNER JOIN CapsPay.Cc_Overhead_Type coh
            ON coh.Eor_Id = cl.Eor_Id
               AND coh.Overhead_Type = 'OTHER'
               AND coh.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Overhead cgo
            ON cgo.Eor_Id = cl.Eor_Id
               AND cgo.Cost_Group_Id = COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)
               AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
               AND cgo.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cl.Eor_Id = cc.Eor_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = ISNULL(ded.Tk1_Val, '')
    WHERE ded.Is_Deleted = 0
          AND ISNULL(ded.Amount, 0) != 0;




    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           ISNULL(fee.Tk1_Val_Fringe, fee.Tk1_Val) AS Tk1_Val,
           fee.Schedule_Occupation_Id,
           fee.Work_Date,
           fee.Work_Date,
           'fee',
           fee.Amount,
           fee.Timecard_Billing_Fee_Id,
           7 AS sort_order
    FROM #timecards t
        JOIN CapsPay.Tc_Timecard_Billing_Fee fee
            ON fee.Timecard_Header_Id = t.Timecard_Header_Id
               AND fee.Is_Deleted = 0;
    --INNER JOIN #tmp_keys
    --    ON #tmp_keys.Eor_Employee_Id = t.Eor_Employee_Id
    --INNER JOIN CapsPay.Cc_Cost_Code cc
    --    ON cc.Tk1_Val = ISNULL(fee.Tk1_Val,'')
    --       AND cc.Is_Deleted = 0
    ----INNER JOIN CapsPay.Pr_Tax_Type taxType
    ----    ON fee.Tax_Type_Id = taxType.Tax_Type_Id
    --INNER JOIN CapsPay.Cc_Cost_Group_Detail ccgd
    --    ON ccgd.Cost_Code_Id = cc.Cost_Code_Id
    --       AND ccgd.Is_Deleted = 0
    --INNER JOIN CapsPay.Cl_Client cl
    --    ON cl.Cost_Group_Id = ccgd.Cost_Group_Id
    --       AND cl.Client_Id = #tmp_keys.Client_Id
    --       AND cl.Is_Deleted = 0
    --INNER JOIN CapsPay.Cc_Cost_Group_Overhead cgo
    --    ON ccgd.Cat_Type_Id = cgo.Cat_Type_Id
    --       AND cgo.Cost_Group_Id = ccgd.Cost_Group_Id
    --       AND cgo.Is_Deleted = 0
    --INNER JOIN CapsPay.Cc_Overhead_Type ot
    --    ON ot.Overhead_Type_Id = cgo.Overhead_Type_Id
    --       AND ot.Eor_Id = #tmp_keys.Eor_Id
    --       AND ot.Is_Deleted = 0
    --        AND 1 = (CASE
    --                                                          WHEN tcrt.overhead_type IS NOT NULL THEN
    --                                                            (SELECT 1
    --                                                             WHERE  tcrt.overhead_type = ot.overhead_type)
    --                                                          ELSE
    --                                                            (SELECT 1
    --                                                             WHERE  LOWER(ot.description) = 'other')
    --                                                        END)



    INSERT INTO #amount
    (
        Timecard_Header_Id,
        Tk1_Val,
        Schedule_Occupation_Id,
        Work_Start_Date,
        Work_End_Date,
        Pay_Type_Code,
        Amount,
        primary_Id,
        sort_order
    )
    SELECT DISTINCT
           t.Timecard_Header_Id,
           ISNULL(wc.Tk1_Val_Fringe, wc.Tk1_Val) AS Tk1_Val,
           wc.Schedule_Occupation_Id,
           wc.Work_Date,
           wc.Work_Date,
           coh.Overhead_Type,
           wc.Amount,
           wc.Timecard_Billing_Workers_Comp_Id,
           8 AS sort_order
    FROM #timecards t
        JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON wc.Timecard_Header_Id = t.Timecard_Header_Id
               AND wc.Is_Deleted = 0
        INNER JOIN #tmp_keys
            ON #tmp_keys.Eor_Employee_Id = t.Eor_Employee_Id
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = #tmp_keys.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = #tmp_keys.Client_Id
        INNER JOIN CapsPay.Cc_Overhead_Type coh
            ON coh.Eor_Id = cl.Eor_Id
               AND coh.Overhead_Type = 'WC'
               AND coh.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Overhead cgo
            ON cgo.Eor_Id = cl.Eor_Id
               AND cgo.Cost_Group_Id = COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)
               AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
               AND cgo.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cl.Eor_Id = cc.Eor_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = ISNULL(wc.Tk1_Val, '')
    WHERE wc.Is_Deleted = 0
          AND ISNULL(wc.Amount, 0) != 0;






    DROP TABLE IF EXISTS #tresult;

    CREATE TABLE #tresult
    (
        [budgetCode] VARCHAR(20),
        [clientName] VARCHAR(100),
        [clientId] INT,
        [InvoiceNumber] BIGINT,
        [invoiceDate] DATE,
        [projectCode] VARCHAR(20),
        [projectTitle] VARCHAR(250),
        [employeeName] VARCHAR(150),
        [ssn] VARCHAR(20),
        [occ] VARCHAR(20),
        [occDescription] VARCHAR(255),
        [Work_Start_Date] DATE,
        [Work_End_Date] DATE,
        [date] VARCHAR(96),
        [PayTypeCode] VARCHAR(200),
        [Amount] DECIMAL(38, 6),
        [sort_order] TINYINT,
        Eor_Employee_Id BIGINT
    );

    INSERT INTO #tresult
    (
        [budgetCode],
        [clientName],
        [clientId],
        [InvoiceNumber],
        [invoiceDate],
        [projectCode],
        [projectTitle],
        [employeeName],
        [ssn],
        [occ],
        [occDescription],
        [Work_Start_Date],
        [Work_End_Date],
        [date],
        [PayTypeCode],
        [Amount],
        [sort_order],
        Eor_Employee_Id
    )
    SELECT DISTINCT
           zz.Tk1_Val AS budgetCode,
           tmp.Client_Name AS clientName,
           tmp.Client_Id AS clientId,
           tmp.Invoice_Num AS InvoiceNumber,
           tmp.Pay_Date AS invoiceDate,
           tmp.Job_Number AS projectCode,
           tmp.Proj_Name AS projectTitle,
           CONCAT(tmp.Last_Name, ', ', tmp.First_Name, ', ', tmp.Middle_Initial) AS employeeName,
           CONCAT('xxx-xx-', RIGHT(tmp.Ssn, 4)) ssn,
           zz.occ,
           zz.occDescription,
           zz.Work_Start_Date,
           zz.Work_End_Date,
           CONCAT(
                     'PAY PERIOD: ',
                     FORMAT(DATEADD(DAY, - (DATEPART(WEEKDAY, tmp.Pay_Date) - 1), tmp.Pay_Date), 'MM/dd/yy'),
                     ' ',
                     '-',
                     ' ',
                     FORMAT(DATEADD(DAY, 7 - DATEPART(WEEKDAY, tmp.Pay_Date), tmp.Pay_Date), 'MM/dd/yy')
                 ) AS date,
           CONCAT(tmp.Last_Name, ', ', tmp.First_Name, ', ', tmp.Middle_Initial, ' ', zz.Pay_Type_Code) AS PayTypeCode,
           zz.Amount,
           zz.sort_order,
           zz.Eor_Employee_Id
    FROM
    (
        SELECT t.Eor_Employee_Id,
               a.Timecard_Header_Id,
               a.Tk1_Val,
               a.Schedule_Occupation_Id,
               a.Work_Start_Date,
               a.Work_End_Date,
               a.Pay_Type_Code,
               SUM(ISNULL(a.Amount, 0.00)) AS Amount,
               occ.Occ_Code AS occ,
               occ.Description AS occDescription,
               a.sort_order
        FROM #amount a
            INNER JOIN #timecards t
                ON t.Timecard_Header_Id = a.Timecard_Header_Id
            INNER JOIN CapsPay.Hg_Schedule_Occupation occ
                ON a.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND occ.Is_Deleted = 0
        GROUP BY t.Eor_Employee_Id,
                 a.Timecard_Header_Id,
                 a.Tk1_Val,
                 a.Schedule_Occupation_Id,
                 a.Work_Start_Date,
                 a.Work_End_Date,
                 a.Pay_Type_Code,
                 occ.Occ_Code,
                 occ.Description,
                 a.sort_order
    ) zz
        JOIN #tmp_keys tmp
            ON zz.Eor_Employee_Id = tmp.Eor_Employee_Id
    ORDER BY zz.sort_order ASC;

    DECLARE @Pay_Date DATE;

    SET @Pay_Date =
    (
        SELECT DISTINCT
               ig.Pay_Date
        FROM CapsPay.Pr_Invoice inv
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
        WHERE inv.Invoice_Num = @P_Invoice_From
              AND inv.Is_Deleted = 0
    );

    INSERT INTO #laborclearing
    (
        --Timecard_Header_Id,
        Tk1_Val,
        date,
        Pay_Type_Code,
        Amount,
        sort_order
    --Eor_Employee_Id
    )
    SELECT DISTINCT
           '070-01' AS Tk1_Val,
           CONCAT(
                     'PAY PERIOD: ',
                     FORMAT(DATEADD(DAY, - (DATEPART(WEEKDAY, @Pay_Date) - 1), @Pay_Date), 'MM/dd/yy'),
                     ' ',
                     '-',
                     ' ',
                     FORMAT(DATEADD(DAY, 7 - DATEPART(WEEKDAY, @Pay_Date), @Pay_Date), 'MM/dd/yy')
                 ) AS date,
           'LABOR CLEARING, INCLUDES NON-TAX ITEMS' AS Pay_Type_Code,
           SUM(ISNULL(a.Amount, 0.00)) AS amount,
           9 AS sort_order
    FROM #amount a
    --JOIN #timecards t
    --    ON t.Timecard_Header_Id = a.Timecard_Header_Id
    --JOIN #tmp_keys tmp
    --    ON t.Eor_Employee_Id = tmp.Eor_Employee_Id
    WHERE sort_order IN ( 1, 2, 3 );
    --GROUP BY CONCAT(
    --                   'PAY PERIOD: ',
    --                   FORMAT(DATEADD(DAY, - (DATEPART(WEEKDAY, @Pay_Date) - 1), @Pay_Date), 'MM/dd/yy'),
    --                   ' ',
    --                   '-',
    --                   ' ',
    --                   FORMAT(DATEADD(DAY, 7 - DATEPART(WEEKDAY, @Pay_Date), @Pay_Date), 'MM/dd/yy')
    --               );

    IF EXISTS (SELECT 1 FROM #amount WHERE sort_order NOT IN ( 1, 2, 3 ))
    BEGIN

        INSERT INTO #laborclearing
        (
            --Timecard_Header_Id,
            Tk1_Val,
            date,
            Pay_Type_Code,
            Amount,
            sort_order
        --Eor_Employee_Id
        )
        SELECT DISTINCT
               '070-02' AS Tk1_Val,
               CONCAT(
                         'PAY PERIOD: ',
                         FORMAT(DATEADD(DAY, - (DATEPART(WEEKDAY, @Pay_Date) - 1), @Pay_Date), 'MM/dd/yy'),
                         ' ',
                         '-',
                         ' ',
                         FORMAT(DATEADD(DAY, 7 - DATEPART(WEEKDAY, @Pay_Date), @Pay_Date), 'MM/dd/yy')
                     ) AS date,
               'FRINGE CLEARING' AS Pay_Type_Code,
               SUM(ISNULL(a.Amount, 0.00)) AS amount,
               9 AS sort_order
        FROM #amount a
        --JOIN #timecards t
        --    ON t.Timecard_Header_Id = a.Timecard_Header_Id
        --JOIN #tmp_keys tmp
        --    ON t.Eor_Employee_Id = tmp.Eor_Employee_Id
        WHERE sort_order NOT IN ( 1, 2, 3 );
    --GROUP BY CONCAT(
    --                   'PAY PERIOD: ',
    --                   FORMAT(DATEADD(DAY, - (DATEPART(WEEKDAY, @Pay_Date) - 1), @Pay_Date), 'MM/dd/yy'),
    --                   ' ',
    --                   '-',
    --                   ' ',
    --                   FORMAT(DATEADD(DAY, 7 - DATEPART(WEEKDAY, @Pay_Date), @Pay_Date), 'MM/dd/yy')
    --               );
    END;

    INSERT INTO #tresult
    (
        [budgetCode],
        [clientName],
        [clientId],
        [InvoiceNumber],
        [invoiceDate],
        [projectCode],
        [projectTitle],
        [employeeName],
        [ssn],
        [occ],
        [occDescription],
        [Work_Start_Date],
        [Work_End_Date],
        [date],
        [PayTypeCode],
        [Amount],
        [sort_order]
    )
    SELECT DISTINCT
           t.Tk1_Val AS budgetCode,
           clientName,
           clientId,
           InvoiceNumber,
           invoiceDate,
           projectCode,
           NULL AS projectTitle,
           '' AS employeeName,
           '' AS ssn,
           '' AS occ,
           '' AS occDescription,
           '' AS Work_Start_Date,
           '' AS Work_End_Date,
           t.date,
           t.Pay_Type_Code,
           (CASE
                WHEN t.Amount > 0 THEN
                    -t.Amount
                ELSE
                    t.Amount
            END
           ) AS [AMOUNT],
           t.sort_order
    FROM #tresult
        INNER JOIN #laborclearing t
            ON 1 = 1;

    DROP TABLE IF EXISTS #concatenatedProjectTitles;
    SELECT DISTINCT
           RE.projectTitle AS concatenatedProjectTitles
    INTO #concatenatedProjectTitles
    FROM #tresult RE
        JOIN #tmp_keys tk
            ON tk.Eor_Employee_Id = RE.Eor_Employee_Id;

    UPDATE res
    SET res.projectTitle = con.concatenatedProjectTitles
    FROM #tresult res
        JOIN
        (
            SELECT DISTINCT
                   STRING_AGG(concatenatedProjectTitles, ', ') AS concatenatedProjectTitles
            FROM #concatenatedProjectTitles
        ) con
            ON 1 = 1
    WHERE res.budgetCode IN ( '070-01', '070-02' );

    SELECT budgetCode AS [Budget Code],
           UPPER(clientName) AS [Client Name],
           clientId AS [Client],
           InvoiceNumber AS [Inv #],
           FORMAT(invoiceDate, 'yyyy/MM/dd') AS [Inv Date],
           UPPER(projectCode) AS [Proj. Cd],
           UPPER(projectTitle) AS [Proj Title],
           UPPER(employeeName) AS [Employee Name],
           ssn AS [SSN],
           UPPER(occ) AS [Occ],
           UPPER(occDescription) AS [Occ Description],
           CASE
               WHEN ISNULL(Work_Start_Date, '') = '' THEN
                   ''
               ELSE
                   FORMAT(Work_Start_Date, 'yyyy/MM/dd')
           END AS [Work From],
           CASE
               WHEN ISNULL(Work_End_Date, '') = '' THEN
                   ''
               ELSE
                   FORMAT(Work_End_Date, 'yyyy/MM/dd')
           END AS [Work To],
           date AS [Date],
           UPPER(PayTypeCode) AS [Description],
           ISNULL(Amount, 0.00) AS [AMOUNT]
    FROM #tresult
    ORDER BY sort_order ASC;
END;