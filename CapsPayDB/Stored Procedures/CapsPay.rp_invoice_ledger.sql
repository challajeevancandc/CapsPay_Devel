SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [CapsPay].[rp_invoice_ledger] @P_Corp              VARCHAR(50),
												@P_Client_Id		 VARCHAR(MAX),
												@P_Project_Id		 BIGINT,
												@P_Invoice_Date_From DATE,
												@P_Invoice_Date_To   DATE,
												@P_Aggregate_By      VARCHAR(50),
												@P_Invoice_State     SMALLINT,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
												@P_Show_Adjustment   SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
												@P_Rpt_Fmt           VARCHAR(50),
												@P_Eor               BIGINT,
												@P_User_Id           BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      -- Description: Dynamic pivot of Invoices
      --
      -- Params:      see above. 
      --
      -- Test:       
  /*
exec capspay.rp_invoice_ledger
@P_Corp = NULL,
@P_Client_Id = 10047,
@P_Project_Id = NULL,
@P_Invoice_Date_From = '2016-01-01',
@P_Invoice_Date_To   = '2016-01-31',
@P_Aggregate_By      = NULL,
@P_Invoice_State     = 0,
@P_Show_Adjustment   = 1,
@P_Rpt_Fmt           = 'CSV',
@P_Eor              = 1,
@P_User_Id          = 1368
*/
 
      DECLARE @preSQL VARCHAR(MAX) = NULL
      DECLARE @group_concat_max_len VARCHAR(8000)
      DECLARE @Field_Delimiter VARCHAR(2)
      DECLARE @ParamStr VARCHAR(8000)
      DECLARE @exSQL VARCHAR(8000)
      DECLARE @BinStr VARCHAR(4000)
	  DECLARE @Sql NVARCHAR(Max);

      SET @group_concat_max_len = 65000

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from iReports/CR, not Application
        BEGIN
            SET @P_Corp = '1'
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Date_From = '2013-01-01'
            SET @P_Invoice_Date_To = '2013-03-31'
            SET @P_Aggregate_By = 'Detail'
            SET @P_Invoice_State = 1
            SET @P_Rpt_Fmt = 'CSV'
            SET @P_User_Id =(SELECT Security_User_Id
                           FROM   CapsPay.Sys_Security_User
                           WHERE  user_id = 'manusd'
                                  AND Is_Deleted = 0)
        END

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Detail'

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 1 -- include
      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 -- sent to AM only
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SET @Field_Delimiter = '|'
      ELSE
        SET @Field_Delimiter = ''


			----------------------------------------------------------------------------------------------------
	-- Temp tables
	  IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL DROP TABLE #tmpKeys;
	  IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL DROP TABLE #tmpGross;
	  IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL DROP TABLE #tmpTx;
	  IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL DROP TABLE #tmpTx2;
	  IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL DROP TABLE #tmpExport;
	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL DROP TABLE #tmp_client_id;
	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL DROP TABLE #tmp_project_id;
	----------------------------------------------------------------------------------------------------

		  -- --------------------------------------
	  -- Find Clients and projects
	  -- --------------------------------------
	  CREATE TABLE #tmp_client_id
	    (
	       client_id INT
	    )

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql

	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @ParamStr = ''

      IF @P_Corp IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Corp: ', (SELECT corp_name
                                                               FROM   CapsPay.Aa_Eor
                                                               WHERE  Eor_Id = @P_Corp), ',')

            IF @P_Client_Id IS NOT NULL
              BEGIN
                  SET @ParamStr = concat(@ParamStr, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                                   concat(';', icl.Am_Customer_Num)
                                                                                            FROM   Capspay.Cl_Client icl
                                                                                            JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                            ORDER  BY
                                                                                             concat(';', icl.Am_Customer_Num)
                                                                                            FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
              END

            IF @P_Project_Id IS NOT NULL
              BEGIN
                  SET @ParamStr = concat(@ParamStr, 'Project : ', (SELECT DISTINCT
                                                                                      STUFF((SELECT DISTINCT
                                                                                                    concat(';', icl.proj_name)
                                                                                             FROM   Capspay.Cl_Project icl
                                                                                             JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                             ORDER  BY
                                                                                              concat(';', icl.proj_name)
                                                                                             FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
              END


      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ',')
            ELSE
              SET @ParamStr = concat(@ParamStr, ',')
        END

      IF @P_Invoice_State IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Invoice State: ', CASE @P_Invoice_State
                                                                         WHEN 0 THEN
                                                                           'Sent To Accounting'
                                                                         WHEN 1 THEN
                                                                           'Finalized, Not Sent To Accounting'
                                                                         WHEN 2 THEN
                                                                           'Not Finalized'
                                                                         ELSE
                                                                           '?'
                                                                       END, ',')

      IF @P_Aggregate_By IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Aggregate By: ', @P_Aggregate_By, ',')

      IF @P_Show_Adjustment IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ',')




      CREATE TABLE #tmpTx
        (
           idtable          BIGINT IDENTITY,
           rowNumber        SMALLINT,
           idInvoice        BIGINT,
           category         SMALLINT,
           category_name    VARCHAR(75),
           category_order   SMALLINT,
           taxable_gross    DECIMAL(20, 2),
           corporate_gross  DECIMAL(20, 2),
           item_description VARCHAR(75),
           sort_order       VARCHAR(50),
           amount           DECIMAL(20, 2),
           PRIMARY KEY(idtable)
        )

      CREATE INDEX ix_tmpTx_idInvoice
        ON #tmpTx(idInvoice)

	  CREATE TABLE #tmpKeys
		(
			idInvoice_group BIGINT,
			idInvoice BIGINT,
			am_customer_num VARCHAR(50),
			invoice_num     VARCHAR(50),
			pay_date        DATE,
			Client_Name     VARCHAR(100),
			Project         VARCHAR(4000),
			contract_type   VARCHAR(4000),
			batch           VARCHAR(4000)

		)

	  CREATE INDEX ix_tmpKeys_idInvoice
        ON #tmpKeys(idInvoice)

      CREATE TABLE #tmpGross
        (
           idInvoice       BIGINT,
           work_start_date DATE,
           work_end_date   DATE
        )

      CREATE INDEX ix_tmpGross_idInvoice
        ON #tmpGross(idInvoice)

      --  -----------------------------------
      --  Grab all the keys
      --  -----------------------------------

	  INSERT #tmpKeys
	  SELECT DISTINCT
			inv_grp.Invoice_Group_Id AS idInvoice_group,
			inv.Invoice_Id as idinvoice,
			cli.am_customer_num,
            inv.invoice_num,
            inv_grp.pay_date,
            cli.client_name,
			REPLACE((STUFF((SELECT DISTINCT
                           concat(',', Proj_Name)
                    FROM   CapsPay.Cl_Project proj1
                    WHERE  MAX(batch.Project_Id) = proj1.Project_Id
                    ORDER  BY
                     concat(',', Proj_Name)
                    FOR XML PATH ('')), 1, 0, '')),'&amp;','&') AS Project,
             STUFF((SELECT DISTINCT
                           concat(',', contract_type)
                    FROM   CapsPay.Cl_Project proj2
					INNER JOIN CapsPay.Hg_Contract_Type htype	on proj2.Contract_Type_Id = htype.Contract_Type_Id
                    WHERE  MAX(inv_grp.Project_Id) = proj2.Project_Id
                    ORDER  BY
                     concat(',', contract_type)
                    FOR XML PATH ('')), 1, 0, '') AS contract_type,
             STUFF((SELECT DISTINCT
                           concat(',', Batch_Id)
                    FROM   CapsPay.Pa_Batch batch1
                    WHERE  MAX(inv.Invoice_Id) = batch1.Invoice_Id
                           AND batch1.Is_Deleted = 0
                    ORDER  BY
                     concat(',', Batch_Id)
                    FOR XML PATH ('')), 1, 0, '') AS Batch
	  FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch ON inv.Invoice_Id = batch.Invoice_Id
                                          AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj ON inv_grp.Project_Id = proj.Project_Id
                                           AND proj.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client cli ON inv_grp.Client_Id = cli.Client_Id
                                         AND cli.Is_Deleted = 0
             LEFT JOIN Capspay.Tc_Timecard_Header tch ON batch.Batch_Id = tch.Batch_Id
                                            AND tch.Is_Deleted = 0

      WHERE  inv_grp.Eor_Id = isnull(@P_Corp, inv_grp.Eor_Id)
             AND ( @P_Client_Id IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
                       AND ( @P_Project_Id IS NULL
                              OR (@P_Project_Id IS NULL
                                  OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id))) )
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND ((@P_Show_Adjustment = 0
                   AND Batch.Batch_Type != 'Adjustment') -- exclude adjustments 
                   OR (@P_Show_Adjustment = 2
                       AND Batch.Batch_Type = 'Adjustment') -- adjustments only
                   OR (@P_Show_Adjustment = 1)-- include (default)
                 )
             AND ((@P_Invoice_State = 0
                   AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                   OR (@P_Invoice_State = 1
                       AND (inv_grp.is_finalized = 1
                            AND inv_grp.is_sent_to_accounting = 0)) -- finalized only
                   OR (@P_Invoice_State = 2
                       AND inv_grp.is_finalized = 0) -- unfinalized
                   OR (@P_Invoice_State = 3)-- don't care
                 )
             AND inv_grp.Is_Deleted = 0
		GROUP BY inv_grp.Invoice_Group_Id,
			inv.Invoice_Id,
			cli.am_customer_num,
            inv.invoice_num,
            inv_grp.pay_date,
            cli.client_name
      -- ------------------------------------
	  -- Work Dates
	  -- ------------------------------------
      
	  INSERT #tmpGross
	  SELECT idinvoice,
			 MIN(work_start_date) AS Work_Start_Date,
			 MAX(Work_End_Date) AS Work_End_Date
	  FROM			 
	  (
	  SELECT #tmpKeys.idInvoice,
             MIN(tcGross.work_start_date) AS work_start_date,
             MAX(tcGross.work_end_date) AS work_end_date
      FROM   #tmpKeys
	  INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
											and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
													and tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcGross	on tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
													AND tcGross.Is_Deleted = 0
	  GROUP BY #tmpKeys.idInvoice
	  UNION ALL 
	  SELECT #tmpKeys.idInvoice,
             MIN(Expense.Expense_Date) AS work_start_date,
             MAX(Expense.Expense_Date) AS work_end_date
      FROM   #tmpKeys
	  INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
											and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
													and tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.tc_expense Expense	on tcHed.Timecard_Header_Id = Expense.Timecard_Header_Id
													AND Expense.Is_Deleted = 0
	  GROUP BY #tmpKeys.idInvoice
	  UNION ALL 
	  SELECT #tmpKeys.idInvoice,
             MIN(Other.Other_Pay_Date) AS work_start_date,
             MAX(Other.Other_Pay_Date) AS work_end_date
      FROM   #tmpKeys
	  INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
											and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
													and tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.Tc_Other_Pay Other	on tcHed.Timecard_Header_Id = Other.Timecard_Header_Id
													AND Other.Is_Deleted = 0
	  GROUP BY #tmpKeys.idInvoice)zz
	  GROUP BY idinvoice
	  
	  
      --  -----------------------------------
      --  Invoice Details
      --  -----------------------------------
      --
      -- -------------------------------------
      --  gross wages (excl misc)
      -- -------------------------------------
      
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT idInvoice,
			 CASE
				WHEN Is_Taxable = 1 THEN
				 'Gross Wages' 
			    ELSE
				  'Miscellaneous & Advances'
				END AS category_name,
             CASE 
				WHEN Is_Taxable = 1 THEN 
					1 
				ELSE 
					2 END AS category,
             CASE 
				WHEN Is_Taxable = 1 THEN 
			 1 
				ELSE 
			 2 END AS category_order,
             CASE
               WHEN is_corp = 0 AND Is_Taxable = 1 THEN
                 'Taxable Gross'
               WHEN is_corp = 1 AND Is_Taxable = 1 THEN
                 'Corporate Gross'
				ELSE
				 description
             END AS item_description,
             CASE
               WHEN is_corp = 0 and is_taxable = 1 THEN
                 'a'
               WHEN is_corp = 1 and is_taxable = 1 THEN
                 'b'
			   ELSE	
				 '1a'
             END AS sort_order,
             SUM(isnull(amount, 0)) AS amount
      FROM   	  
	  (
	  SELECT #tmpKeys.idInvoice,
			 CASE 
				WHEN emp.Employee_Type_Id = 2 THEN 
					1
				ELSE 
					0
			 END AS is_corp,
			 payType.Is_Taxable, 
			 payType.Description,
			 tcGross.G_Gross as amount			 
      FROM   #tmpKeys
	  INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
											and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
													and tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcGross	on tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
													AND tcGross.Is_Deleted = 0
	  INNER JOIN CapsPay.Eo_Eor_Employee emp		on tcHed.Eor_Employee_Id = emp.Eor_Employee_Id
	  INNER JOIN CapsPay.Pr_Pay_Type payType		on tcGross.Pay_Type_Id = payType.Pay_Type_Id
	  UNION ALL 
	  SELECT #tmpKeys.idInvoice,
			 CASE 
				WHEN emp.Employee_Type_Id = 2 THEN 
					1
				ELSE 
					0
			 END AS is_corp,
			 payType.Is_Taxable, 
			 payType.Description,
			 expense.Expense_Amount as amount
      FROM   #tmpKeys
	  INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
											and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
													and tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.vw_tc_expense Expense	on tcHed.Timecard_Header_Id = Expense.Timecard_Header_Id
													AND Expense.Is_Deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee emp		on tcHed.Eor_Employee_Id = emp.Eor_Employee_Id
	  INNER JOIN CapsPay.Pr_Pay_Type payType		on expense.Pay_Type_Id = payType.Pay_Type_Id
	  UNION ALL 
	  SELECT #tmpKeys.idInvoice,
             CASE 
				WHEN emp.Employee_Type_Id = 2 THEN 
					1
				ELSE 
					0
			 END AS is_corp,
			 payType.Is_Taxable, 
			 payType.Description,
			 other.Other_Pay_Total_Gross as amount
      FROM   #tmpKeys
	  INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
											and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
													and tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.vw_Tc_Other_Pay Other	on tcHed.Timecard_Header_Id = Other.Timecard_Header_Id
													AND Other.Is_Deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee emp		on tcHed.Eor_Employee_Id = emp.Eor_Employee_Id
	  INNER JOIN CapsPay.Pr_Pay_Type payType		on other.Pay_Type_Id = payType.Pay_Type_Id
	  )zz
      GROUP BY idInvoice,
			 CASE
				WHEN Is_Taxable = 1 THEN
				 'Gross Wages' 
			    ELSE
				  'Miscellaneous & Advances'
				END,
             CASE 
				WHEN Is_Taxable = 1 THEN 
					1 
				ELSE 
					2 END,
             CASE 
				WHEN Is_Taxable = 1 THEN 
			 1 
				ELSE 
			 2 END,
             CASE
               WHEN is_corp = 0 AND Is_Taxable = 1 THEN
                 'Taxable Gross'
               WHEN is_corp = 1 AND Is_Taxable = 1 THEN
                 'Corporate Gross'
				ELSE
				 description
             END,
             CASE
               WHEN is_corp = 0 and is_taxable = 1 THEN
                 'a'
               WHEN is_corp = 1 and is_taxable = 1 THEN
                 'b'
			   ELSE	
				 '1a'
             END


      -- -------------------------------------
      --  Misc & Adv: billable deductions
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT Batch.Invoice_Id,
             'Miscellaneous & Advances' AS category_name,
             2 AS category,
             1 AS category_order,
             isnull(dedType.description, '') AS item_description,
             '1a' AS sort_order,
             SUM(isnull(ded.Amount, 0)) AS amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice inv ON #tmpKeys.idInvoice = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch Batch ON inv.Invoice_Id = Batch.Invoice_Id
                                          AND Batch.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON Batch.Batch_Id = tcHeader.Batch_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                              AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded ON tcHeader.Timecard_Header_Id = ded.Timecard_Header_Id
                                                       AND ded.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dedType ON ded.Deduction_Type_Id = dedType.Deduction_Type_Id
      GROUP  BY
        Batch.Invoice_Id,
        isnull(dedType.description, '')


      -- -------------------------------------
      --  Union Fringes
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT Batch.Invoice_Id,
             'Union Fringes' AS category_name,
             3 AS category,
             1 AS category_order,
             isnull(unLocal.description, '') AS item_description,
             isnull(unLocal.description, '') AS sort_order,
             SUM(isnull(fringe.fringe_amount, 0)) AS amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice inv ON #tmpKeys.idInvoice = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN Capspay.Pa_Batch Batch ON inv.Invoice_Id = Batch.Invoice_Id
                                          AND Batch.Is_Deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.Batch_Id = tcHeader.Batch_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                              AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Fringe fringe ON tcHeader.Timecard_Header_Id = fringe.Timecard_Header_Id
                                             AND fringe.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Line frLine ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                                                 AND frLine.Is_Bill_To_Client = 1
             INNER JOIN CapsPay.Fr_Fringe_Type frType ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
             INNER JOIN CapsPay.Tc_Timecard_Day tcDay ON fringe.Timecard_Day_Id = tcDay.Timecard_Day_Id
                                                 AND tcDay.Is_Deleted = 0
             INNER JOIN CapsPay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(fringe.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
             INNER JOIN CapsPay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
             INNER JOIN CapsPay.Hg_Union_Contract unCont ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
             INNER JOIN CapsPay.Ax_Union_Local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_Id
      WHERE  frType.is_holiday = 0
             AND frType.is_vacation = 0
      GROUP  BY
        Batch.Invoice_Id,
        isnull(unLocal.description, '')


      -- -------------------------------------
      --  Taxes
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT Batch.Invoice_Id,
             'Employer Taxes' AS category_name,
             4 AS category,
             1 AS category_order,
             COALESCE(taxType.description, '') AS item_description,
             isnull(MAX(taxType.sort_order), '1') AS sort_order,
             SUM(isnull(tax.amount, 0)) AS amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice inv ON #tmpKeys.idInvoice = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN Capspay.Pa_Batch Batch ON inv.Invoice_Id = Batch.Invoice_Id
                                          AND Batch.Is_Deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.Batch_Id = tcHeader.Batch_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                              AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax ON tcHeader.Timecard_Header_Id = tax.Timecard_Header_Id
                                                       AND tax.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType ON tax.Tax_Type_Id = taxType.Tax_Type_Id
      GROUP  BY
        Batch.Invoice_Id,
        COALESCE(taxType.description, '')

      -- -------------------------------------
      --  W/C
      -- -------------------------------------   
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT Batch.Invoice_Id,
             'Workers Compensation' AS category_name,
             5 AS category,
             1 AS category_order,
             concat('Workers Compensation ', isnull(wc.work_state, '')) AS item_description,
             wc.work_state AS sort_order,
             SUM(isnull(wc.amount, 0)) AS amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice inv ON #tmpKeys.idInvoice = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN Capspay.Pa_Batch Batch ON inv.Invoice_Id = Batch.Invoice_Id
                                          AND Batch.Is_Deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.Batch_Id = tcHeader.Batch_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                              AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc ON tcHeader.Timecard_Header_Id = wc.Timecard_Header_Id
                                                       AND wc.Is_Deleted = 0
      GROUP  BY
        Batch.Invoice_Id,
        concat('Workers Compensation ', isnull(wc.work_state, '')),
        wc.work_state


      -- -------------------------------------
      --  Handling Fees
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT Batch.Invoice_Id,
             'Handling Fees' AS category_name,
             6 AS category,
             1 AS category_order,
             COALESCE(fee.description, feeType.description) AS item_description,
             feeType.fee_type AS sort_order,
             SUM(isnull(fee.amount, 0)) AS bill_amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice inv ON #tmpKeys.idInvoice = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN Capspay.Pa_Batch Batch ON inv.Invoice_Id = Batch.Invoice_Id
                                          AND Batch.Is_Deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.Batch_Id = tcHeader.Batch_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                              AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee ON tcHeader.Timecard_Header_Id = fee.Timecard_Header_Id
                                                       AND fee.Is_Deleted = 0
             INNER JOIN CapsPay.cf_fee_type feeType ON fee.Fee_Type_Id = feeType.Fee_Type_Id      
      GROUP  BY
        Batch.Invoice_Id,
        COALESCE(fee.description, feeType.description),
        feeType.fee_type

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      -- -------------------------------------
      --  Batch Fees
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category_name,
              category,
              category_order,
              item_description,
              sort_order,
              amount)
      SELECT Batch.Invoice_Id,
             'Handling Fees' AS category_name,
             6 AS category,
             2 AS category_order,
             COALESCE(billing.description, isnull(feeType.description, '')) AS item_description,
             2 AS sort_order,
             SUM(isnull(billing.amount, 0)) AS amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice inv ON #tmpKeys.idInvoice = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch Batch ON inv.Invoice_Id = Batch.Invoice_Id
                                          AND Batch.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch_Billing billing ON Batch.Batch_Id = billing.Batch_Id
                                                    AND billing.Is_Deleted = 0
             LEFT JOIN CapsPay.Cf_Fee_Type feeType ON billing.Fee_Type_Id = feeType.Fee_Type_Id
             INNER JOIN CapsPay.Cl_Project proj ON Batch.Project_Id = proj.Project_Id
             LEFT JOIN CapsPay.Cl_Client_Fee clientfee ON proj.Client_Id = clientfee.Client_Id
                                                  AND billing.Fee_Type_Id = clientfee.Fee_Type_Id
                                                  AND clientfee.Is_Deleted = 0
												  AND clientfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clientfee.Client_Fee_Id
																				AND fee.Effective_Date<=inv_grp.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,inv_grp.Pay_Date)
																				 END )>inv_grp.Pay_Date
																				AND fee.Is_Deleted=0)
      GROUP  BY
        Batch.Invoice_Id,
        COALESCE(billing.description, isnull(feeType.description, ''))

      -- 	----------------------------------------
      --	Pivot the category or item_description to columns
      --	depending on aggregations and output for CSV
      --	----------------------------------------
      --  clean up the item_descriptions - remove apostrophe
      UPDATE #tmpTx
      SET    item_description = REPLACE(item_description, '''', ' ')

      SET @exSQL = CAST(NULL AS VARCHAR(8000))

      --
      --	output table
      --
      

      CREATE TABLE #tmpExport
        (
           record_order  INT NOT NULL,
           ouput_sort    VARCHAR(100),
           output_record VARCHAR(MAX) DEFAULT '' NOT NULL
        )



      IF(SELECT COUNT(*)
         FROM   #tmpTx) = 0
        INSERT #tmpExport
        SELECT 0,
               '0',
               'no data found for parameters entered'
      ELSE
        BEGIN
            IF @P_Aggregate_By = 'Client'
              BEGIN
                  INSERT #tmpExport
                  SELECT 0,
                         NULL,
                         concat('Customer#', @Field_Delimiter, 'Total')

                  --	sum amount by client
                  INSERT #tmpExport
                  SELECT 1,
                         #tmpKeys.am_customer_num,
                         concat(#tmpKeys.am_customer_num, @Field_Delimiter, SUM(amount))
                  FROM   #tmpKeys
                         LEFT JOIN #tmpTx ON #tmpKeys.idInvoice = #tmpTx.idInvoice
                  GROUP  BY
                    #tmpKeys.am_customer_num
                  ORDER  BY
                    #tmpKeys.am_customer_num
              END


            --
            --	for Detail or Summary build the columns dynamically
            --
            IF @P_Aggregate_By != 'Client'
              --
              --	prepare statements based on aggregation (Detail or Summary)
              --	----------------
              --	column headings
              --	----------------
              BEGIN
				 IF @P_Aggregate_By = 'Detail'
				 BEGIN
					INSERT #tmpExport
					SELECT 0,
						NULL,
						concat('Customer#', @Field_Delimiter, 'Invoice#', @Field_Delimiter
								+ 'Inv Date', @Field_Delimiter, 'Project',  @Field_Delimiter
								+ 'Work Start', @Field_Delimiter, 'Work End', @Field_Delimiter
								+ 'Project Type', @Field_Delimiter, 'Batch',@Field_Delimiter
								+ 'Inv Grp',  @Field_Delimiter,

								(
										SELECT TOP(1) STUFF((SELECT DISTINCT concat(isnull(item_description,''), @Field_Delimiter)  FROM   #tmpTx
										ORDER  BY 1
										FOR XML PATH ('')), 1, 0, '')
								)
								+ 'Invoice Total')
					FROM #tmpKeys
					ORDER BY 1
					OFFSET 0 ROWS
					FETCH NEXT 1 ROWS ONLY
				
					



					  INSERT #tmpExport
						SELECT 1,
						MAX(#tmpKeys.invoice_num) AS invoice_num,
						concat(
							MAX(#tmpKeys.am_customer_num), @Field_Delimiter,
							MAX(#tmpKeys.invoice_num), @Field_Delimiter,
							MAX(#tmpKeys.pay_date), @Field_Delimiter,
							MAX(#tmpKeys.Project), @Field_Delimiter,
							isnull(MAX(#tmpGross.work_start_date),''),  @Field_Delimiter,
							isnull(MAX(#tmpGross.work_end_date),''),@Field_Delimiter,
							isnull(MAX(#tmpKeys.contract_type),''), @Field_Delimiter,
							MAX(#tmpKeys.Batch),@Field_Delimiter,
							MAX(#tmpKeys.idInvoice_group), @Field_Delimiter,
							(
								SELECT STUFF((SELECT concat(SUM(isnull(t2.amount, 0)), @Field_Delimiter)  FROM   
								(
												SELECT  t3.idInvoice, t3.category, t3.item_description, COALESCE(t1.amount, 0) AS amount FROM #tmpTx t1
												RIGHT JOIN (
													SELECT  category, item_description, #tmpKeys.idInvoice AS idInvoice   FROM #tmpTx t1
													WHERE  t1.idInvoice = #tmpKeys.idInvoice
													UNION 
													SELECT DISTINCT category, item_description, #tmpKeys.idInvoice AS idInvoice FROM #tmpTx
												) t3
												ON t1.category = t3.category AND t1.item_description = t3.item_description
												AND   t1.idInvoice = #tmpKeys.idInvoice
												-- ORDER BY t3.item_description
								) t2
								WHERE t2.idInvoice = #tmpKeys.idInvoice
								GROUP BY t2.category, t2.item_description
								ORDER BY t2.item_description
								FOR XML PATH ('')), 1, 0, '')
							),
							SUM(amount)
						)
						FROM #tmpKeys
							LEFT JOIN #tmpTx
								ON #tmpKeys.idInvoice = #tmpTx.idInvoice
							LEFT JOIN #tmpGross
								on #tmpKeys.idInvoice = #tmpgross.idInvoice
						GROUP BY #tmpKeys.idInvoice
						ORDER BY 1, 2
					END
					ELSE
					BEGIN
						INSERT #tmpExport
						SELECT 0,
						NULL,
						concat('Customer#', @Field_Delimiter, 'Invoice#', @Field_Delimiter
								+ 'Inv Date', @Field_Delimiter, 'Project',  @Field_Delimiter
								+ 'Work Start', @Field_Delimiter, 'Work End', @Field_Delimiter
								+ 'Project Type', @Field_Delimiter, 'Batch',@Field_Delimiter
								+ 'Inv Grp',  @Field_Delimiter,

								(
										SELECT TOP(1) STUFF((SELECT DISTINCT concat(isnull(category_name,''), @Field_Delimiter)  FROM   #tmpTx
										ORDER  BY 1
										FOR XML PATH ('')), 1, 0, '')
								)
								+ 'Invoice Total')
					FROM #tmpKeys
					ORDER BY 1
					OFFSET 0 ROWS
					FETCH NEXT 1 ROWS ONLY
					

					  INSERT #tmpExport
						SELECT 1,
						MAX(#tmpKeys.invoice_num) AS invoice_num,
						concat(
							MAX(#tmpKeys.am_customer_num), @Field_Delimiter,
							MAX(#tmpKeys.invoice_num), @Field_Delimiter,
							MAX(#tmpKeys.pay_date), @Field_Delimiter,
							MAX(#tmpKeys.Project), @Field_Delimiter,
							isnull(MAX(#tmpGross.work_start_date),''),  @Field_Delimiter,
							isnull(MAX(#tmpGross.work_end_date),''),@Field_Delimiter,
							isnull(MAX(#tmpKeys.contract_type),''), @Field_Delimiter,
							MAX(#tmpKeys.Batch),@Field_Delimiter,
							MAX(#tmpKeys.idInvoice_group), @Field_Delimiter,
							(
								SELECT STUFF((SELECT concat(SUM(isnull(t2.amount, 0)), @Field_Delimiter)  FROM   
								(
												SELECT  t3.idInvoice, t3.category, t3.category_name, COALESCE(t1.amount, 0) AS amount FROM #tmpTx t1
												RIGHT JOIN (
													SELECT  category, category_name, #tmpKeys.idInvoice AS idInvoice   FROM #tmpTx t1
													WHERE  t1.idInvoice = #tmpKeys.idInvoice
													UNION 
													SELECT DISTINCT category, category_name, #tmpKeys.idInvoice AS idInvoice FROM #tmpTx
												) t3
												ON t1.category = t3.category AND t1.category_name = t3.category_name
												AND   t1.idInvoice = #tmpKeys.idInvoice
												-- ORDER BY t3.item_description
								) t2
								WHERE t2.idInvoice = #tmpKeys.idInvoice
								GROUP BY t2.category, t2.category_name
								ORDER BY t2.category_name
								FOR XML PATH ('')), 1, 0, '')
							),
							SUM(amount)
						)
						FROM #tmpKeys
							LEFT JOIN #tmpTx
								ON #tmpKeys.idInvoice = #tmpTx.idInvoice
							LEFT JOIN #tmpGross
								on #tmpKeys.idInvoice = #tmpgross.idInvoice
						GROUP BY #tmpKeys.idInvoice
						ORDER BY 1, 2
					END
              END
        END

      --
      --  output the CSV - replace any commas with space, then replace any '|' with comma 
      --
      SET @exSQL = NULL

      (SELECT REPLACE((REPLACE(output_record, ',', ' ')), '|', ',') AS output_record
       FROM   #tmpExport)
      --ORDER BY record_order,ouput_sort)
      UNION ALL
      (SELECT concat('Criteria:, ', @ParamStr) AS output_record)

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
	  IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL DROP TABLE #tmpKeys;
	  IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL DROP TABLE #tmpTx;
	  IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL DROP TABLE #tmpExport;
	----------------------------------------------------------------------------------------------------

  END













GO
