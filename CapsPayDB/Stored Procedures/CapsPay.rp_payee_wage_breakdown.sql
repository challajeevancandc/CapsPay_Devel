SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_payee_wage_breakdown]
    @P_Client_Id VARCHAR(MAX),
    @P_Invoice_Num_From VARCHAR(50),
    @P_Invoice_Num_To VARCHAR(50),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Union_Local_Id VARCHAR(MAX),
    @P_Rpt_Fmt VARCHAR(50) = 'csv',
    @P_User_Id BIGINT,
    @P_Eor BIGINT
AS

----EXEC [CapsPay].[rp_payee_wage_breakdown] 8289,null,null,'2024-01-09','2024-10-09',null,'csv',1,1

--DECLARE @P_Client_Id VARCHAR(MAX) = 8289,
--        @P_Invoice_Num_From VARCHAR(50) = NULL,
--        @P_Invoice_Num_To VARCHAR(50) = NULL,
--        @P_Invoice_Date_From DATE = '2024-01-09',
--        @P_Invoice_Date_To DATE = '2024-10-09',
--        @P_Union_Local_Id VARCHAR(MAX),
--        @P_Rpt_Fmt VARCHAR(50) = 'csv',
--        @P_Eor BIGINT = 1,
--        @P_User_Id BIGINT;

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF (
           ISNULL(@P_Client_Id, '') = ''
           AND ISNULL(@P_Invoice_Date_From, '') = ''
           AND ISNULL(@P_Invoice_Num_From, '') = ''
       )
    BEGIN
        RETURN;
    END;

    DECLARE @DateDifference INT;

    SET @DateDifference = DATEDIFF(DAY, @P_Invoice_Date_From, @P_Invoice_Date_To);


    -- Check if the difference exceeds more than an year
    IF @DateDifference > 366
    BEGIN
        THROW 50000, 'The date range should not exceed more than an year', 1;
    END;

    --  -----------------------------------
    --  check for valid parameters
    --  -----------------------------------

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        SET @P_Eor = '1';
    IF @P_Invoice_Num_From = ''
        SET @P_Invoice_Num_From = NULL;
    IF @P_Invoice_Num_To = ''
        SET @P_Invoice_Num_To = NULL;
    IF @P_Invoice_Num_To IS NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From;

    DECLARE @ParamStr VARCHAR(8000);
    DECLARE @Username VARCHAR(8000);
    DECLARE @Sql NVARCHAR(MAX);

    -- --------------------------------------
    -- Find Clients 
    -- --------------------------------------
    DROP TABLE IF EXISTS #tmp_client_id;
    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');
    EXEC sp_executesql @Sql;

    DROP TABLE IF EXISTS #tmp_union_local_id;
    CREATE TABLE #tmp_union_local_id
    (
        union_local_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_union_local_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

    --  -----------------------------------
    --  Parameter/criteria string
    --  -----------------------------------

    SET @Username =
    (
        SELECT CONCAT(ISNULL((usr.First_Name), ''), ' ', ISNULL((usr.Last_Name), ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );

    SET @ParamStr = '';

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(   @ParamStr,
                                  'Client : ',
                        (
                            SELECT STUFF(
                                   (
                                       SELECT DISTINCT
                                              CONCAT(';', cl.Am_Customer_Num)
                                       FROM CapsPay.Cl_Client cl
                                           JOIN #tmp_client_id
                                               ON #tmp_client_id.client_id = cl.Client_Id
                                       ORDER BY CONCAT(';', cl.Am_Customer_Num)
                                       FOR XML PATH('')
                                   ),
                                   1,
                                   1,
                                   ''
                                        ) AS Client_name
                        ),
                                  ';    '
                              );
    END;



    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ', FORMAT(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', FORMAT(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ',');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ',');
    END;


    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ', CONVERT(VARCHAR, @P_Invoice_Num_From));

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To));
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ',');
    END;

    --DECLARE @P_Start_Date DATETIME = '2023-01-01',
    --        @P_End_Date DATETIME = '2024-10-01',
    --        @P_Client VARCHAR(100) = 'test01';



    -- Drop Temp Tables
    IF OBJECT_ID('tempdb..#temp') IS NOT NULL
        DROP TABLE #temp;
    IF OBJECT_ID('tempdb..#tax') IS NOT NULL
        DROP TABLE #tax;
    IF OBJECT_ID('tempdb..#wc') IS NOT NULL
        DROP TABLE #wc;
    IF OBJECT_ID('tempdb..#phw') IS NOT NULL
        DROP TABLE #phw;
    IF OBJECT_ID('tempdb..#hf') IS NOT NULL
        DROP TABLE #hf;
    IF OBJECT_ID('tempdb..#adv') IS NOT NULL
        DROP TABLE #adv;
    DECLARE @P_Start_Date DATETIME = '2023-01-01',
            @V_Start DATETIME = '2023-01-01',
            @V_End DATE,
            @P_End_Date DATETIME = '2024-10-01',
            @P_Client VARCHAR(100) = 'test01',
            @V_Client VARCHAR(10);


    -- ER TAXES
    SELECT ps.Eor_Employee_Id,
           tax.Schedule_Occupation_Id,
           ig.Project_Id,
           ig.Invoice_Group_Id,
           SUM(   CASE
                      WHEN pt.Overhead_Type = 'FICA' THEN
                          tax.Amount
                      ELSE
                          0
                  END
              ) fica,
           SUM(   CASE
                      WHEN pt.Overhead_Type = 'MED' THEN
                          tax.Amount
                      ELSE
                          0
                  END
              ) medi,
           SUM(   CASE
                      WHEN pt.Overhead_Type = 'FUI' THEN
                          tax.Amount
                      ELSE
                          0
                  END
              ) fui,
           SUM(   CASE
                      WHEN pt.Overhead_Type = 'SUI' THEN
                          tax.Amount
                      ELSE
                          0
                  END
              ) sui,
           SUM(   CASE
                      WHEN pt.Overhead_Type = 'SDI' THEN
                          tax.Amount
                      ELSE
                          0
                  END
              ) sdi,
           SUM(   CASE
                      WHEN pt.Overhead_Type = 'OTHER' THEN
                          tax.Amount
                      ELSE
                          0
                  END
              ) other
    INTO #tax
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ps.Is_Deleted = 0
               AND ig.Is_Error = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax
            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
               AND tax.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type pt
            ON tax.Tax_Type_Id = pt.Tax_Type_Id
               AND pt.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = ig.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = tch.Union_Local_Id
               AND un.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR ig.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  @P_Invoice_Num_From IS NOT NULL
                  AND @P_Invoice_Num_From = @P_Invoice_Num_To
              )
          )
          AND cl.Am_Customer_Num IN
              (
                  SELECT icl.Am_Customer_Num
                  FROM CapsPay.Cl_Client icl
                      JOIN #tmp_client_id
                          ON #tmp_client_id.client_id = icl.Client_Id
                             AND icl.Is_Deleted = 0
              )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
          )
          AND
          (
              @P_Union_Local_Id IS NULL
              OR (un.Union_Local_Id IN
                  (
                      SELECT union_local_id FROM #tmp_union_local_id
                  )
                 )
          )
    GROUP BY ps.Eor_Employee_Id,
             tax.Schedule_Occupation_Id,
             ig.Project_Id,
             ig.Invoice_Group_Id;




    -- WC
    SELECT ps.Eor_Employee_Id,
           wc.Schedule_Occupation_Id,
           ig.Project_Id,
           ig.Invoice_Group_Id,
           SUM(wc.Amount) wc
    INTO #wc
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Error = 0
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON tch.Timecard_Header_Id = wc.Timecard_Header_Id
               AND wc.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = tch.Union_Local_Id
               AND un.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR ig.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  @P_Invoice_Num_From IS NOT NULL
                  AND @P_Invoice_Num_From = @P_Invoice_Num_To
              )
          )
          AND cl.Am_Customer_Num IN
              (
                  SELECT icl.Am_Customer_Num
                  FROM CapsPay.Cl_Client icl
                      JOIN #tmp_client_id
                          ON #tmp_client_id.client_id = icl.Client_Id
                             AND icl.Is_Deleted = 0
              )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
          )
          AND
          (
              @P_Union_Local_Id IS NULL
              OR (un.Union_Local_Id IN
                  (
                      SELECT union_local_id FROM #tmp_union_local_id
                  )
                 )
          )
    GROUP BY ps.Eor_Employee_Id,
             wc.Schedule_Occupation_Id,
             ig.Project_Id,
             ig.Invoice_Group_Id;


    -- PH&amp;W and Training
    SELECT ps.Eor_Employee_Id,
           tcf.Schedule_Occupation_Id,
           ig.Project_Id,
           ig.Invoice_Group_Id,
           ISNULL(
                     SUM(   CASE
                                WHEN fty.Fringe_Sub_Type = 'CSATF'
                                     OR fty.Fringe_Sub_Type LIKE '%IAP%' -- provided and determined by client (health &amp; welfare only)
                                     OR fty.Fringe_Sub_Type LIKE '%AHP%'
                                     OR fty.Fringe_Sub_Type LIKE '%RHP%' THEN
                                    tcf.Fringe_Amount
                                ELSE
                                    0
                            END
                        ),
                     0
                 ) hw,
           ISNULL(
                     SUM(   CASE
                                WHEN fty.Fringe_Sub_Type <> 'CSATF'
                                     AND fty.Fringe_Sub_Type NOT LIKE '%IAP%' -- provided and determined by client (pension only)
                                     AND fty.Fringe_Sub_Type NOT LIKE '%AHP%'
                                     AND fty.Fringe_Sub_Type NOT LIKE '%RHP%' THEN
                                    tcf.Fringe_Amount
                                ELSE
                                    0
                            END
                        ),
                     0
                 ) p
    INTO #phw
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Error = 0
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Fringe tcf
            ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
               AND tcf.Is_Deleted = 0
        INNER JOIN CapsPay.Fr_Fringe_Line fln
            ON tcf.Fr_Fringe_Line_Id = fln.Fr_Fringe_Line_Id
               AND fln.Is_Info_Only = 0
        INNER JOIN CapsPay.Fr_Fringe_Type fty
            ON fln.Fr_Fringe_Type_Id = fty.Fr_Fringe_Type_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = tch.Union_Local_Id
               AND un.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR ig.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  @P_Invoice_Num_From IS NOT NULL
                  AND @P_Invoice_Num_From = @P_Invoice_Num_To
              )
          )
          AND cl.Am_Customer_Num IN
              (
                  SELECT icl.Am_Customer_Num
                  FROM CapsPay.Cl_Client icl
                      JOIN #tmp_client_id
                          ON #tmp_client_id.client_id = icl.Client_Id
                             AND icl.Is_Deleted = 0
              )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
          )
          AND
          (
              @P_Union_Local_Id IS NULL
              OR (un.Union_Local_Id IN
                  (
                      SELECT union_local_id FROM #tmp_union_local_id
                  )
                 )
          )
    GROUP BY ps.Eor_Employee_Id,
             tcf.Schedule_Occupation_Id,
             ig.Project_Id,
             ig.Invoice_Group_Id;


    -- HF
    SELECT ps.Eor_Employee_Id,
           fee.Schedule_Occupation_Id,
           ig.Project_Id,
           ig.Invoice_Group_Id,
           SUM(   CASE
                      WHEN fee.Description LIKE 'hand%' THEN
                          fee.Amount
                      ELSE
                          0
                  END
              ) hf,
           SUM(   CASE
                      WHEN fee.Description LIKE 'post%' THEN
                          fee.Amount
                      ELSE
                          0
                  END
              ) postage
    INTO #hf
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Error = 0
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee
            ON tch.Timecard_Header_Id = fee.Timecard_Header_Id
               AND fee.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = tch.Union_Local_Id
               AND un.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR ig.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  @P_Invoice_Num_From IS NOT NULL
                  AND @P_Invoice_Num_From = @P_Invoice_Num_To
              )
          )
          AND cl.Am_Customer_Num IN
              (
                  SELECT icl.Am_Customer_Num
                  FROM CapsPay.Cl_Client icl
                      JOIN #tmp_client_id
                          ON #tmp_client_id.client_id = icl.Client_Id
                             AND icl.Is_Deleted = 0
              )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
          )
          AND
          (
              @P_Union_Local_Id IS NULL
              OR (un.Union_Local_Id IN
                  (
                      SELECT union_local_id FROM #tmp_union_local_id
                  )
                 )
          )
          AND
          (
              fee.Description LIKE 'hand%'
              OR fee.Description LIKE '%post%'
          )
    GROUP BY ps.Eor_Employee_Id,
             fee.Schedule_Occupation_Id,
             ig.Project_Id,
             ig.Invoice_Group_Id;


    -- ADV
    SELECT ps.Eor_Employee_Id,
           ded.Schedule_Occupation_Id,
           ig.Project_Id,
           ig.Invoice_Group_Id,
           SUM(ded.Amount) deductionAmount
    INTO #adv
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Error = 0
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
            ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
               AND ded.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Deduction_Type dedty
            ON ded.Deduction_Type_Id = dedty.Deduction_Type_Id
               AND dedty.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = tch.Union_Local_Id
               AND un.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR ig.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  @P_Invoice_Num_From IS NOT NULL
                  AND @P_Invoice_Num_From = @P_Invoice_Num_To
              )
          )
          AND cl.Am_Customer_Num IN
              (
                  SELECT icl.Am_Customer_Num
                  FROM CapsPay.Cl_Client icl
                      JOIN #tmp_client_id
                          ON #tmp_client_id.client_id = icl.Client_Id
                             AND icl.Is_Deleted = 0
              )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
          )
          AND
          (
              @P_Union_Local_Id IS NULL
              OR (un.Union_Local_Id IN
                  (
                      SELECT union_local_id FROM #tmp_union_local_id
                  )
                 )
          )
          AND dedty.Description LIKE '%adv%'
    GROUP BY ps.Eor_Employee_Id,
             ded.Schedule_Occupation_Id,
             ig.Project_Id,
             ig.Invoice_Group_Id;


    -- WAGES/Final Query
    SELECT inv.Invoice_Num AS InvoiceNumber,
           ig.Pay_Date AS invoiceDate,
           ps.Pay_Date AS checkDate,
           ps.Check_Number AS checkNumber,
           ISNULL(pp.Amount, 0) AS checkNetAmount,
           proj.Project_Id AS projectId,
           proj.Proj_Name AS projectName,
           proj.Job_Number AS jobNumber,
           CONCAT('xxx-xx-', RIGHT(ps.Ssn, 4)) payeeNumber,
           ps.Payee AS payeeName,
           ISNULL(corp.Corp_Name, '') fsoName,
           CASE
               WHEN corp.Fed_Id IS NULL
                    OR corp.Fed_Id = '' THEN
                   ''
               ELSE
                   CONCAT('xxx-xx-', RIGHT(ISNULL(corp.Fed_Id, ''), 4))
           END AS fsoNumber,
           occ.Description AS occupation,
           occ.Wcomp_Type_Code AS payType,
           eor_emp_addr.State AS residentState,
           min_work_date AS firstWorkDate,
           max_work_date AS lastWorkDate,
           SUM(zz.hr) hoursWorked,
           SUM(zz.tax) taxableWages,
           SUM(zz.corp) corpWages,
           taxable_reimbursements_gross AS reimbursements,
           ISNULL(t.fica, 0) FICACharge,
           ISNULL(t.fui, 0) FUTACharge,
           ISNULL(t.medi, 0) MEDICharge,
           ISNULL(t.sui, 0) SUICharge,
           ISNULL(t.sdi, 0) SDICharge,
           ISNULL(t.other, 0) otherTaxCharge,
           ISNULL(wc.wc, 0) workerCompCharge,
           (ISNULL(t.fica, 0) + ISNULL(t.medi, 0) + ISNULL(t.fui, 0) + ISNULL(t.sui, 0) + ISNULL(t.sdi, 0)
            + ISNULL(t.other, 0) + ISNULL(wc.wc, 0)
           ) totalTaxCharge,
           ISNULL(phw.p, 0) pensionCharge,
           ISNULL(phw.hw, 0) phwCharge,
           ISNULL(hf.hf, 0) + ISNULL(hf.postage, 0) totalHandlingFees,
           ISNULL(adv.deductionAmount, 0) deductionAmount,
           (SUM(zz.vac) + SUM(zz.hol)) AS vacHolPay,
           SUM(zz.non) AS nontaxWages,
           cl.Client_Name AS clientName,
           mas.Last_Name AS lastName,
           mas.First_Name AS firstName,
           MAX(office.Process_Center_Name) AS processCenterName,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_1), '')) AS addrLine1,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_2), '')) AS addrLine2,
           MAX(ISNULL(office.Addr_City, '')) AS addrCity,
           MAX(ISNULL(office.Addr_State, '')) AS addrState,
           MAX(ISNULL(office.Addr_Zip, '')) AS addrZip,
           MAX(ISNULL(office.Addr_Country, '')) AS addrCountry,
           MAX(ISNULL(office.Phone, '')) AS phone,
           MAX(ISNULL(Aa_Eor.Corp_Name, '')) AS eor_name,
           CASE
               WHEN MAX(Aa_Eor.Logo_Path) IS NULL
                    OR MAX(Aa_Eor.Logo_Path) = '' THEN
                   ''
               ELSE
                   MAX(Aa_Eor.Logo_Path)
           END AS logoPath,
           @Username AS userName,
           @ParamStr AS params
    FROM
    (
        SELECT MIN(tcg.Work_Start_Date) AS min_work_date,
               MAX(tcg.Work_End_Date) AS max_work_date,
               ps.Eor_Employee_Id,
               tcg.Schedule_Occupation_Id,
               ig.Project_Id,
               ig.Invoice_Group_Id,
               ps.Pay_Sheet_Id,
               SUM(   CASE
                          WHEN tcg.Is_Taxable = 1
                               AND ps.Employee_Type_Id <> 2
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tcg.G_Gross
                          ELSE
                              0
                      END
                  ) tax,
               SUM(   CASE
                          WHEN tcg.Is_Taxable = 0
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tcg.G_Gross
                          ELSE
                              0
                      END
                  ) non,
               SUM(   CASE
                          WHEN tcg.Is_Taxable = 1
                               AND ps.Employee_Type_Id = 2
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tcg.G_Gross
                          ELSE
                              0
                      END
                  ) corp,
               SUM(   CASE
                          WHEN pt.Is_Vacation = 1
                               AND pt.Is_Holiday = 0 THEN
                              tcg.G_Gross
                          ELSE
                              0
                      END
                  ) vac,
               SUM(   CASE
                          WHEN pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 1 THEN
                              tcg.G_Gross
                          ELSE
                              0
                      END
                  ) hol,
               SUM(   CASE
                          WHEN sch.Is_Exempt_Ind = 1
                               AND pt.is_worked_hours = 1 THEN
                              tcg.G_Hours * 8
                          WHEN sch.Is_Exempt_Ind = 0
                               AND pt.is_worked_hours = 1 THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) hr,
               SUM(   CASE
                          WHEN ps.Employee_Type_Id <> 2
                               AND ISNULL(tcg.Is_Taxable, 1) = 1
                               AND ISNULL(pt.Is_Expense, 1) = 1
                               AND NOT (
                                           ISNULL(pt.Is_Holiday, 0) = 1
                                           OR ISNULL(pt.Is_Vacation, 0) = 1
                                       ) THEN
                              ISNULL(tcg.G_Hours, 0)
                          ELSE
                              0
                      END
                  ) AS taxable_reimbursements_gross
        FROM CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Error = 0
                   AND ps.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation occ
                ON tcg.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sch
                ON occ.Schedule_Id = sch.Schedule_Id
                   AND sch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON ig.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pt
                ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                   AND pt.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND un.Is_Deleted = 0
        WHERE ig.Is_Deleted = 0
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR ig.Pay_Date
              BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
              )
              AND
              (
                  ig.Is_Sent_To_Accounting = 1
                  OR
                  (
                      @P_Invoice_Num_From IS NOT NULL
                      AND @P_Invoice_Num_From = @P_Invoice_Num_To
                  )
              )
              AND cl.Am_Customer_Num IN
                  (
                      SELECT icl.Am_Customer_Num
                      FROM CapsPay.Cl_Client icl
                          JOIN #tmp_client_id
                              ON #tmp_client_id.client_id = icl.Client_Id
                                 AND icl.Is_Deleted = 0
                  )
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (un.Union_Local_Id IN
                      (
                          SELECT union_local_id FROM #tmp_union_local_id
                      )
                     )
              )
        GROUP BY ps.Eor_Employee_Id,
                 tcg.Schedule_Occupation_Id,
                 ig.Project_Id,
                 ig.Invoice_Group_Id,
                 ps.Pay_Sheet_Id
        UNION ALL
        SELECT MIN(tce.Expense_Date) AS min_work_date,
               MAX(tce.Expense_Date) AS max_work_date,
               ps.Eor_Employee_Id,
               tce.Schedule_Occupation_Id,
               ig.Project_Id,
               ig.Invoice_Group_Id,
               ps.Pay_Sheet_Id,
               SUM(   CASE
                          WHEN tce.Is_Taxable = 1
                               AND ps.Employee_Type_Id <> 2
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tce.Expense_Amount
                          ELSE
                              0
                      END
                  ) tax,
               SUM(   CASE
                          WHEN tce.Is_Taxable = 0
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tce.Expense_Amount
                          ELSE
                              0
                      END
                  ) non,
               SUM(   CASE
                          WHEN tce.Is_Taxable = 1
                               AND ps.Employee_Type_Id = 2
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tce.Expense_Amount
                          ELSE
                              0
                      END
                  ) corp,
               SUM(   CASE
                          WHEN pt.Is_Vacation = 1
                               AND pt.Is_Holiday = 0 THEN
                              tce.Expense_Amount
                          ELSE
                              0
                      END
                  ) vac,
               SUM(   CASE
                          WHEN pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 1 THEN
                              tce.Expense_Amount
                          ELSE
                              0
                      END
                  ) hol,
               0 AS hr,
               SUM(   CASE
                          WHEN ps.Employee_Type_Id <> 2
                               AND ISNULL(tce.Is_Taxable, 1) = 1
                               AND ISNULL(pt.Is_Expense, 1) = 1
                               AND NOT (
                                           ISNULL(pt.Is_Holiday, 0) = 1
                                           OR ISNULL(pt.Is_Vacation, 0) = 1
                                       ) THEN
                              ISNULL(tce.Expense_Amount, 0)
                          ELSE
                              0
                      END
                  ) AS taxable_reimbursements_gross
        FROM CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Error = 0
                   AND ps.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON ig.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pt
                ON tce.Pay_Type_Id = pt.Pay_Type_Id
                   AND pt.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tch.Union_Local_Id
                   AND un.Is_Deleted = 0
        WHERE ig.Is_Deleted = 0
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR ig.Pay_Date
              BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
              )
              AND
              (
                  ig.Is_Sent_To_Accounting = 1
                  OR
                  (
                      @P_Invoice_Num_From IS NOT NULL
                      AND @P_Invoice_Num_From = @P_Invoice_Num_To
                  )
              )
              AND cl.Am_Customer_Num IN
                  (
                      SELECT icl.Am_Customer_Num
                      FROM CapsPay.Cl_Client icl
                          JOIN #tmp_client_id
                              ON #tmp_client_id.client_id = icl.Client_Id
                                 AND icl.Is_Deleted = 0
                  )
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (un.Union_Local_Id IN
                      (
                          SELECT union_local_id FROM #tmp_union_local_id
                      )
                     )
              )
        GROUP BY ps.Eor_Employee_Id,
                 tce.Schedule_Occupation_Id,
                 ig.Project_Id,
                 ig.Invoice_Group_Id,
                 ps.Pay_Sheet_Id
        UNION ALL
        SELECT MIN(tco.Other_Pay_Date) AS min_work_date,
               MAX(tco.Other_Pay_Date) AS max_work_date,
               ps.Eor_Employee_Id,
               tco.Schedule_Occupation_Id,
               ig.Project_Id,
               ig.Invoice_Group_Id,
               ps.Pay_Sheet_Id,
               SUM(   CASE
                          WHEN tco.Is_Taxable = 1
                               AND ps.Employee_Type_Id <> 2
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tco.Other_Pay_Total_Gross
                          ELSE
                              0
                      END
                  ) tax,
               SUM(   CASE
                          WHEN tco.Is_Taxable = 0
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tco.Other_Pay_Total_Gross
                          ELSE
                              0
                      END
                  ) non,
               SUM(   CASE
                          WHEN tco.Is_Taxable = 1
                               AND ps.Employee_Type_Id = 2
                               AND pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 0 THEN
                              tco.Other_Pay_Total_Gross
                          ELSE
                              0
                      END
                  ) corp,
               SUM(   CASE
                          WHEN pt.Is_Vacation = 1
                               AND pt.Is_Holiday = 0 THEN
                              tco.Other_Pay_Total_Gross
                          ELSE
                              0
                      END
                  ) vac,
               SUM(   CASE
                          WHEN pt.Is_Vacation = 0
                               AND pt.Is_Holiday = 1 THEN
                              tco.Other_Pay_Total_Gross
                          ELSE
                              0
                      END
                  ) hol,
               0 AS hr,
               SUM(   CASE
                          WHEN ps.Employee_Type_Id <> 2
                               AND ISNULL(tco.Is_Taxable, 1) = 1
                               AND ISNULL(pt.Is_Expense, 1) = 1
                               AND NOT (
                                           ISNULL(pt.Is_Holiday, 0) = 1
                                           OR ISNULL(pt.Is_Vacation, 0) = 1
                                       ) THEN
                              ISNULL(tco.Other_Pay_Total_Gross, 0)
                          ELSE
                              0
                      END
                  ) AS taxable_reimbursements_gross
        FROM CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Error = 0
                   AND ps.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON ig.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pt
                ON tco.Pay_Type_Id = pt.Pay_Type_Id
                   AND pt.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tch.Union_Local_Id
                   AND un.Is_Deleted = 0
        WHERE ig.Is_Deleted = 0
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR ig.Pay_Date
              BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
              )
              AND
              (
                  ig.Is_Sent_To_Accounting = 1
                  OR
                  (
                      @P_Invoice_Num_From IS NOT NULL
                      AND @P_Invoice_Num_From = @P_Invoice_Num_To
                  )
              )
              AND cl.Am_Customer_Num IN
                  (
                      SELECT icl.Am_Customer_Num
                      FROM CapsPay.Cl_Client icl
                          JOIN #tmp_client_id
                              ON #tmp_client_id.client_id = icl.Client_Id
                                 AND icl.Is_Deleted = 0
                  )
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (un.Union_Local_Id IN
                      (
                          SELECT union_local_id FROM #tmp_union_local_id
                      )
                     )
              )
        GROUP BY ps.Eor_Employee_Id,
                 tco.Schedule_Occupation_Id,
                 ig.Project_Id,
                 ig.Invoice_Group_Id,
                 ps.Pay_Sheet_Id
    ) zz
        INNER JOIN CapsPay.Eo_Eor_Employee eor
            ON zz.Eor_Employee_Id = eor.Eor_Employee_Id
               AND eor.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Master mas
            ON eor.Eor_Employee_Master_Id = mas.Eor_Employee_Master_Id
               AND mas.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
            ON eor.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
               AND corp.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation occ
            ON zz.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
               AND occ.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON zz.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON zz.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON zz.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON zz.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office office
            ON ig.Invoice_Office_Id = office.Office_Id
               AND office.Is_Deleted = 0
        INNER JOIN CapsPay.Aa_Eor Aa_Eor
            ON ig.Eor_Id = Aa_Eor.Eor_Id
               AND Aa_Eor.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Payment pp
            ON zz.Pay_Sheet_Id = pp.Pay_Sheet_Id
               AND pp.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
               AND eor_emp_addr.Is_Deleted = 0
        LEFT JOIN #tax t
            ON zz.Eor_Employee_Id = t.Eor_Employee_Id
               AND zz.Schedule_Occupation_Id = t.Schedule_Occupation_Id
               AND zz.Project_Id = t.Project_Id
               AND zz.Invoice_Group_Id = t.Invoice_Group_Id
        LEFT JOIN #wc wc
            ON zz.Eor_Employee_Id = wc.Eor_Employee_Id
               AND zz.Schedule_Occupation_Id = wc.Schedule_Occupation_Id
               AND zz.Project_Id = wc.Project_Id
               AND zz.Invoice_Group_Id = wc.Invoice_Group_Id
        LEFT JOIN #phw phw
            ON zz.Eor_Employee_Id = phw.Eor_Employee_Id
               AND zz.Schedule_Occupation_Id = phw.Schedule_Occupation_Id
               AND zz.Project_Id = phw.Project_Id
               AND zz.Invoice_Group_Id = phw.Invoice_Group_Id
        LEFT JOIN #hf hf
            ON zz.Eor_Employee_Id = hf.Eor_Employee_Id
               AND zz.Schedule_Occupation_Id = hf.Schedule_Occupation_Id
               AND zz.Project_Id = hf.Project_Id
               AND zz.Invoice_Group_Id = hf.Invoice_Group_Id
        LEFT JOIN #adv adv
            ON zz.Eor_Employee_Id = adv.Eor_Employee_Id
               AND zz.Schedule_Occupation_Id = adv.Schedule_Occupation_Id
               AND zz.Project_Id = adv.Project_Id
               AND zz.Invoice_Group_Id = adv.Invoice_Group_Id
    GROUP BY inv.Invoice_Num,
             ig.Pay_Date,
             ps.Pay_Date,
             ps.Check_Number,
             proj.Project_Id,
             proj.Proj_Name,
             cl.Client_Name,
             CONCAT('xxx-xx-', RIGHT(ps.Ssn, 4)),
             mas.Last_Name,
             mas.First_Name,
             CASE
                 WHEN corp.Fed_Id IS NULL
                      OR corp.Fed_Id = '' THEN
                     ''
                 ELSE
                     CONCAT('xxx-xx-', RIGHT(ISNULL(corp.Fed_Id, ''), 4))
             END,
             ISNULL(corp.Corp_Name, ''),
             occ.Description,
             occ.Wcomp_Type_Code,
             ISNULL(t.fica, 0),
             ISNULL(t.medi, 0),
             ISNULL(t.fui, 0),
             ISNULL(t.sui, 0),
             ISNULL(t.sdi, 0),
             ISNULL(t.other, 0),
             (ISNULL(t.fica, 0) + ISNULL(t.medi, 0) + ISNULL(t.fui, 0) + ISNULL(t.sui, 0) + ISNULL(t.sdi, 0)
              + ISNULL(t.other, 0) + ISNULL(wc.wc, 0)
             ),
             ISNULL(wc.wc, 0),
             ISNULL(phw.p, 0),
             ISNULL(phw.hw, 0),
             ISNULL(adv.deductionAmount, 0),
             ISNULL(hf.hf, 0),
             ISNULL(hf.postage, 0),
             proj.Job_Number,
             ps.Payee,
             eor_emp_addr.State,
             min_work_date,
             max_work_date,
             ISNULL(pp.Amount, 0),
             zz.taxable_reimbursements_gross
    ORDER BY ig.Pay_Date DESC;


END;