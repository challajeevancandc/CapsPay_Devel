<<<<<<< HEAD
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_payroll_register_summary_YTD]  
		@P_Office                 TINYINT,
        @P_Client_Id              VARCHAR(MAX),
        @P_Project_Id             VARCHAR(MAX),
        @P_Client_Prod_Job_Num_Id INT,
        @P_Invoice_Group_Id_From  BIGINT,
        @P_Invoice_Group_Id_To    BIGINT,
        @P_Invoice_Num_From       BIGINT,
        @P_Invoice_Num_To         BIGINT,
        @P_Batch_From             BIGINT,
        @P_Batch_To               BIGINT,
        @P_Ssn_From               VARCHAR(10),
        @P_Ssn_To                 VARCHAR(10),
        @P_Invoice_Date_From      DATE,
        @P_Invoice_Date_To        DATE,
        @P_Work_Date_From         DATE,
        @P_Work_Date_To           DATE,
        @P_Check_Date_From        DATE,
        @P_Check_Date_To          DATE,
        @P_Aggregate_By           VARCHAR(50),
        @P_Eor_Id                 TINYINT,
        @P_User_Id                INT         
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Sql NVARCHAR(MAX);

    BEGIN TRY
        --  temp tables and variables

        DROP TABLE IF EXISTS #tmpkeys;
        DROP TABLE IF EXISTS Tmpkeys2;
        DROP TABLE IF EXISTS #tmptx;
        DROP TABLE IF EXISTS #tmptxagg;
        DROP TABLE IF EXISTS #tmptxagg2;
        DROP TABLE IF EXISTS #tmpctab;
        DROP TABLE IF EXISTS #tmp_client_id;
        DROP TABLE IF EXISTS #tmp_project_id;
        DROP TABLE IF EXISTS #tmp_gross_lines;

        CREATE TABLE #tmpkeys (pay_sheet_id BIGINT,
                               Eor_Employee_Id INT
                                   PRIMARY KEY (pay_sheet_id));

        CREATE TABLE #tmpctab (table_id BIGINT IDENTITY,
                               pay_sheet_id BIGINT NOT NULL,
                               rownum BIGINT,
                               pay_type_code VARCHAR(50),
                               pay_sort_order VARCHAR(10),
                               pay_cost_code VARCHAR(100),
                               pay_work_state VARCHAR(20),
                               pay_units DECIMAL(18, 4),
                               hour_units DECIMAL(18, 4),
                               pay_rate DECIMAL(18, 4),
                               pay_amount DECIMAL(18, 2),
                               pay_taxable_gross DECIMAL(18, 2),
                               pay_nontaxable_gross DECIMAL(18, 2),
                               pay_taxable_units DECIMAL(18, 2),
                               pay_nontaxable_units DECIMAL(18, 2),
                               hour_taxable_units DECIMAL(18, 2),
                               hour_nontaxable_units DECIMAL(18, 2),
                               ded_type_code VARCHAR(100),
                               ded_cost_code VARCHAR(100),
                               Curr_ded_amount DECIMAL(18, 2),
                               Ytd_ded_amount DECIMAL(18, 2),
                               PRIMARY KEY (table_id));

        CREATE TABLE #tmptx (table_id BIGINT IDENTITY,
                             pay_sheet_id BIGINT,
                             tx_type VARCHAR(10),
                             tx_order BIGINT,
                             rownum BIGINT NULL,
                             tx_item VARCHAR(100),
                             work_state VARCHAR(20),
                             pay_units DECIMAL(18, 4),
                             hour_units DECIMAL(18, 4),
                             tx_rate DECIMAL(18, 4),
                             sort_order INT,
                             cost_code VARCHAR(100),
                             Current_deduction_amount DECIMAL(18, 2),
                             Ytd_deduction_amount DECIMAL(18, 2),
                             pay_taxable_gross DECIMAL(18, 2),
                             pay_nontaxable_gross DECIMAL(18, 2),
                             pay_taxable_units DECIMAL(18, 2),
                             pay_nontaxable_units DECIMAL(18, 2),
                             hour_taxable_units DECIMAL(18, 2),
                             hour_nontaxable_units DECIMAL(18, 2),
                             is_negative_adjustment TINYINT,
                             PRIMARY KEY (table_id));

        CREATE TABLE #tmptxagg (id BIGINT IDENTITY,
                                pay_sheet_id BIGINT,
                                tx_type VARCHAR(10),
                                tx_order BIGINT,
                                rownum BIGINT NULL,
                                tx_item VARCHAR(100),
                                work_state VARCHAR(20),
                                pay_units DECIMAL(18, 4),
                                hour_units DECIMAL(18, 4),
                                tx_rate DECIMAL(18, 4),
                                sort_order INT,
                                cost_code VARCHAR(100),
                                Current_deduction_amount DECIMAL(18, 2),
                                Ytd_deduction_amount DECIMAL(18, 2),
                                pay_taxable_gross DECIMAL(18, 2),
                                pay_nontaxable_gross DECIMAL(18, 2),
                                pay_taxable_units DECIMAL(18, 2),
                                pay_nontaxable_units DECIMAL(18, 2),
                                hour_taxable_units DECIMAL(18, 2),
                                hour_nontaxable_units DECIMAL(18, 2),
                                is_negative_adjustment TINYINT,
                                PRIMARY KEY (id));
        DROP TABLE IF EXISTS #tmp_client_id;
        CREATE TABLE #tmp_client_id (client_id INT);

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;
        DROP TABLE IF EXISTS #tmp_project_id;
        CREATE TABLE #tmp_project_id (project_id INT);

        SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;
        DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
        CREATE TABLE #tmp_client_prod_job_num_id (client_prod_job_num_id BIGINT);

        SET @Sql
            = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
              + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        --  Grab the keys
        INSERT INTO #tmpkeys (pay_sheet_id,
                              Eor_Employee_Id)
        SELECT      ps.Pay_Sheet_Id,
                    emp.Eor_Employee_Id
          FROM      CapsPay.Pr_Invoice_Group ig
         INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id          = inv.Invoice_Group_Id
           AND inv.Is_Deleted               = 0
         INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id               = pb.Invoice_Id
           AND pb.Is_Deleted                = 0
         --  capture all invoices/batches when a single invoice number/batch is supplied            
         INNER JOIN CapsPay.Pr_Invoice inv2
            ON ig.Invoice_Group_Id          = inv2.Invoice_Group_Id
           AND inv2.Is_Deleted              = 0
         INNER JOIN CapsPay.Pa_Batch pb2
            ON inv2.Invoice_Id              = pb2.Invoice_Id
           AND pb2.Is_Deleted               = 0
         INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id          = ig.Invoice_Group_Id
           AND ig.Is_Deleted                = 0
         INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id              = tch.Pay_Sheet_Id
           AND tch.Is_Deleted               = 0
         INNER JOIN CapsPay.Cl_Project proj
            ON ig.Project_Id                = proj.Project_Id
           AND proj.Is_Deleted              = 0
         INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id                 = cl.Client_Id
           AND cl.Is_Deleted                = 0
         INNER JOIN CapsPay.Ax_Office office
            ON pb.Office_Id                 = office.Office_Id
           AND office.Is_Deleted            = 0
         INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON ps.Eor_Employee_Id           = emp.Eor_Employee_Id
           AND emp.Is_Deleted               = 0
         INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
            ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND emp_m.Is_Deleted             = 0
         WHERE      ig.Eor_Id                     = @P_Eor_Id
           AND      (   @P_Invoice_Group_Id_From IS NULL
                   OR   (ig.Invoice_Group_Id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
           AND      (   @P_Invoice_Num_From IS NULL
                   OR   (inv.Invoice_Num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
           AND      (   @P_Batch_From IS NULL
                   OR   (pb.Batch_Id BETWEEN @P_Batch_From AND @P_Batch_To))
           AND      (   @P_Ssn_From IS NULL
                   OR   (emp_m.SSN BETWEEN @P_Ssn_From AND @P_Ssn_To))
           AND      (   @P_Office IS NULL
                   OR   (office.Office_Id              = @P_Office))
           AND      (   @P_Client_Id IS NULL
                   OR   (cl.Client_Id IN ( SELECT * FROM #tmp_client_id )))
           AND      (   @P_Project_Id IS NULL
                   OR   (proj.Project_Id IN ( SELECT * FROM #tmp_project_id )))
           AND      (   @P_Client_Prod_Job_Num_Id IS NULL
                   OR   (proj.Job_Number IN ( SELECT * FROM #tmp_client_prod_job_num_id )))
           AND      (   @P_Invoice_Date_From IS NULL
                   OR   (ig.Pay_Date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
           AND      (   @P_Work_Date_From IS NULL
                   OR   (tch.Start_Of_Week BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
           AND      (   @P_Check_Date_From IS NULL
                   OR   (ps.Pay_Date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
           AND      (   ig.Is_Sent_To_Accounting       = 1
                   OR   (   (   @P_Invoice_Group_Id_From IS NOT NULL
                          AND   @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                       OR   (   @P_Invoice_Num_From IS NOT NULL
                          AND   @P_Invoice_Num_From        = @P_Invoice_Num_To)
                       OR   (   @P_Batch_From IS NOT NULL
                          AND   @P_Batch_From              = @P_Batch_To)))
           AND      ig.Is_Deleted                      = 0
         GROUP BY ps.Pay_Sheet_Id,
                  emp.Eor_Employee_Id;


        SELECT *
          INTO #tmp_gross_lines
          FROM (
                   --Gross
                   SELECT            tcg.Work_State,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
<<<<<<< HEAD
                                     tcg.Pay_Type_Id,
                                     COALESCE(tcg.Tk1_Val, tcd.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tcg.Tk2_Val, tcd.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tcg.Tk3_Val, tcd.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tcg.Tk4_Val, tcd.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tcg.Tk5_Val, tcd.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tcg.G_Calc_Pay_Rate AS calc_rate,
                                     tcg.G_Hours AS pay_units,
                                     tcg.G_Gross AS pay_amount,
                                     tcg.Is_Taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.Tc_Timecard_Day tcd
                       ON tcd.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tcd.Is_Deleted            = 0
                    INNER JOIN       CapsPay.vw_Tc_Timecard_Gross tcg
                       ON tcg.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tcg.Timecard_Day_Id       = tcd.Timecard_Day_Id
                      AND tcg.Is_Deleted            = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted         = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id     = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted = 0
                   UNION ALL
                   --Hour card expenses with no timecard day
                   SELECT            tcg.Work_State,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
                                     tcg.Pay_Type_Id,
                                     COALESCE(tcg.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tcg.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tcg.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tcg.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tcg.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tcg.G_Calc_Pay_Rate AS calc_rate,
                                     tcg.G_Hours AS pay_units,
                                     tcg.G_Gross AS pay_amount,
                                     tcg.Is_Taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.vw_Tc_Timecard_Gross tcg
                       ON tcg.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tcg.Is_Deleted            = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted         = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id     = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted = 0
                      AND            tcg.Timecard_Day_Id IS NULL
                   --Expenses
                   UNION ALL
                   SELECT            loc.Loc_State AS work_state,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
                                     tce.Pay_Type_Id,
                                     COALESCE(tce.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tce.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tce.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tce.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tce.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tce.Expense_Rate AS calc_rate,
                                     tce.Expense_Quantity AS pay_units,
                                     tce.Expense_Amount AS pay_amount,
                                     tce.Is_Taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.vw_Tc_Expense tce
                       ON tce.Timecard_Header_Id       = tch.Timecard_Header_Id
                      AND tce.Is_Deleted               = 0
                    INNER JOIN       CapsPay.Cl_Project_Location proj_loc
                       ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                      AND proj_loc.Is_Deleted          = 0
                    INNER JOIN       CapsPay.Su_Location loc
                       ON loc.Location_Id              = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                      AND loc.Is_Deleted               = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted            = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id        = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted       = 0
                      AND            ISNULL(tch.Timecard_Type_Id, 0) != 5
                   --Other Pay
                   UNION ALL
                   SELECT            loc.Loc_State AS work_state,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
                                     tco.Pay_Type_Id,
                                     COALESCE(tco.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tco.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tco.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tco.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tco.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tco.Other_Pay_Rate AS calc_rate,
                                     tco.Other_Pay_Quantity AS pay_units,
                                     tco.Other_Pay_Total_Gross AS pay_amount,
                                     Is_Taxable AS is_taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.vw_Tc_Other_Pay tco
                       ON tco.Timecard_Header_Id       = tch.Timecard_Header_Id
                      AND tco.Is_Deleted               = 0
                    INNER JOIN       CapsPay.Cl_Project_Location proj_loc
                       ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                      AND proj_loc.Is_Deleted          = 0
                    INNER JOIN       CapsPay.Su_Location loc
                       ON loc.Location_Id              = proj_loc.Location_Id
                      AND loc.Is_Deleted               = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted            = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id        = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted       = 0
                      AND            ISNULL(tch.Timecard_Type_Id, 0) != 5) AS a;

        --Transactions
        --Earnings - gross pay
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            work_state,
                            pay_units,
                            hour_units,
                            tx_rate,
                            sort_order,
                            cost_code,
                            Current_deduction_amount,
                            pay_taxable_gross,
                            pay_nontaxable_gross,
                            pay_taxable_units,
                            pay_nontaxable_units,
                            hour_taxable_units,
                            hour_nontaxable_units,
                            is_negative_adjustment)
        SELECT            0,
                          'PAY' AS tx_type,
                          pt.Description AS tx_item,
                          tcg.Work_State,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 0 THEN ISNULL(tcg.pay_units, 0)
                                   ELSE 0 END) AS pay_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 1 THEN ISNULL(tcg.pay_units, 0)
                                   ELSE 0 END) AS hour_units,
                          tcg.calc_rate AS tx_rate,
                          pt.Sort_Order AS sort_order,
                          CONCAT(
                              ISNULL((tcg.tk1_val), ''),
                              CASE
                                   WHEN ISNULL((tcg.tk2_val), '') > '' THEN CONCAT('.', tcg.tk2_val)
                                   ELSE '' END,
                              CASE
                                   WHEN ISNULL((tcg.tk3_val), '') > '' THEN CONCAT('.', tcg.tk3_val)
                                   ELSE '' END,
                              CASE
                                   WHEN ISNULL((tcg.tk4_val), '') > '' THEN CONCAT('.', tcg.tk4_val)
                                   ELSE '' END,
                              CASE
                                   WHEN ISNULL((tcg.tk5_val), '') > '' THEN CONCAT('.', tcg.tk5_val)
                                   ELSE '' END) AS cost_code,
                          SUM(tcg.pay_amount) AS Current_deduction_amount,
                          SUM(CASE
                                   WHEN  ISNULL(tcg.Is_Taxable, 1) = 1 THEN tcg.pay_amount
                                   ELSE 0 END) AS pay_taxable_gross,
                          SUM(CASE
                                   WHEN  ISNULL(tcg.Is_Taxable, 1) = 0 THEN tcg.pay_amount
                                   ELSE 0 END) AS pay_nontaxable_gross,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 0 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS pay_taxable_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 0 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS pay_nontaxable_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 1 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS hour_taxable_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 1 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS hour_nontaxable_units,
                          tcha.Is_Negative_Adjustment
          FROM            #tmp_gross_lines tcg
         INNER JOIN       CapsPay.Tc_Timecard_Header tch
            ON tcg.Timecard_Header_Id  = tch.Timecard_Header_Id
           AND tch.Is_Deleted          = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted         = 0
          LEFT JOIN       CapsPay.Pr_Pay_Type pt
            ON tcg.Pay_Type_Id         = pt.Pay_Type_Id
         GROUP BY tcg.Work_State,
                  pt.Sort_Order,
                  pt.Description,
                  tcg.Work_State,
                  tcg.calc_rate,
                  CONCAT(
                      ISNULL((tcg.tk1_val), ''),
                      CASE
                           WHEN ISNULL((tcg.tk2_val), '') > '' THEN CONCAT('.', tcg.tk2_val)
                           ELSE '' END,
                      CASE
                           WHEN ISNULL((tcg.tk3_val), '') > '' THEN CONCAT('.', tcg.tk3_val)
                           ELSE '' END,
                      CASE
                           WHEN ISNULL((tcg.tk4_val), '') > '' THEN CONCAT('.', tcg.tk4_val)
                           ELSE '' END,
                      CASE
                           WHEN ISNULL((tcg.tk5_val), '') > '' THEN CONCAT('.', tcg.tk5_val)
                           ELSE '' END),
                  tcha.Is_Negative_Adjustment
         ORDER BY pt.Sort_Order,
                  pt.Description,
                  tcg.Work_State,
                  tcg.calc_rate,
                  tcha.Is_Negative_Adjustment;

        --  Deductions - employee tax
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            #tmpkeys.pay_sheet_id,
                          'DED',
                          CASE
                               WHEN ISNULL((emp_tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', emp_tax.State)
                               ELSE taxType.Description END AS tx_item,
                          taxType.Sort_Order AS sort_order,
                          SUM(ISNULL(emp_tax.Amount, 0)) AS Current_deduction_amount,
                          0 AS Ytd_deduction_amount,
                          tcha.Is_Negative_Adjustment AS is_negative_adjustment
          FROM            #tmpkeys
         INNER JOIN       CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id           = #tmpkeys.pay_sheet_id
           AND tch.Is_Deleted             = 0
         INNER JOIN       CapsPay.Ps_Eor_Tax emp_tax
            ON emp_tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND emp_tax.Is_Employee_Tax    = 1
           AND emp_tax.Is_Deleted         = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id    = tch.Timecard_Header_Id
           AND tcha.Is_Deleted            = 0
         INNER JOIN       CapsPay.Pr_Tax_Type taxType
            ON emp_tax.Tax_Type_Id        = taxType.Tax_Type_Id
           AND taxType.Is_Deleted         = 0
         GROUP BY #tmpkeys.pay_sheet_id, CASE
                       WHEN ISNULL((emp_tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', emp_tax.State)
                       ELSE taxType.Description END,
                  taxType.Sort_Order,
                  tcha.Is_Negative_Adjustment
         ORDER BY taxType.Sort_Order,
                  tx_item;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.Pay_Sheet_Id,
                          'DED',
                          CASE
                               WHEN ISNULL((tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', tax.State)
                               ELSE taxType.Description END AS tx_item,
                          taxType.Sort_Order AS sort_order,
                          0 AS Current_deduction_amount,
						SUM(  ISNULL(tax.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
	FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   JOIN            CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tax.Is_Deleted           = 0 
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
         INNER JOIN       CapsPay.Pr_Tax_Type taxType
            ON tax.Tax_Type_Id          = taxType.Tax_Type_Id
           AND taxType.Is_Deleted       = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
         WHERE             tax.Is_Employee_Tax                    = 1 
           AND          (    (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         
						 OR (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
			       GROUP BY  keys.Pay_Sheet_Id, CASE
                       WHEN ISNULL((tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', tax.State)
                       ELSE taxType.Description END,
                  taxType.Sort_Order,
                  tcadj.Is_Negative_Adjustment
         ORDER BY taxType.Sort_Order,
                  tx_item;

   --  Deductions - regular
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            #tmpkeys.pay_sheet_id,
                          'DED',
                          ded_type.Description,
                          10000,
                          SUM(ISNULL(ded.Amount, 0)) AS Current_deduction_amount,
                          0 AS Ytd_deduction_amount,
                          tcha.Is_Negative_Adjustment AS is_negative_adjustment
          FROM            #tmpkeys
         INNER JOIN       CapsPay.Tc_Timecard_Header tch
            ON #tmpkeys.pay_sheet_id   = tch.Pay_Sheet_Id
           AND tch.Is_Deleted          = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted         = 0
         INNER JOIN       CapsPay.Tc_Timecard_Deduction ded
            ON tch.Timecard_Header_Id  = ded.Timecard_Header_Id
           AND ded.Is_Deleted          = 0
           AND ded.Is_Not_Taken        = 0
         INNER JOIN       CapsPay.Pr_Deduction_Type ded_type
            ON ded.Deduction_Type_Id   = ded_type.Deduction_Type_Id
         GROUP BY #tmpkeys.pay_sheet_id, ded_type.Description,
                  tcha.Is_Negative_Adjustment
         ORDER BY ded_type.Description;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.pay_sheet_id,
                          'DED',
                          dedType.Description,
                          10000,
                          0 AS Current_deduction_amount,
                          SUM(ISNULL(ded.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
         FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   JOIN            CapsPay.Tc_Timecard_Deduction ded
            ON  ded.Timecard_Header_Id = tch.Timecard_Header_Id
           AND ded.Is_Deleted           = 0 
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
         INNER JOIN           CapsPay.Pr_Deduction_Type dedType
            ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
           AND dedType.Is_Deleted        = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
         WHERE            ded.Is_Deleted              = 0
           AND            (   (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         OR   (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
         GROUP BY keys.pay_sheet_id, dedType.Description,
                  tcadj.Is_Negative_Adjustment
         ORDER BY dedType.Description;
		
		 
        --  Deductions - garnishments
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT      #tmpkeys.pay_sheet_id,
<<<<<<< HEAD
                    'DED' AS tx_type,
                    garn_type.Garnishment_Type,
                    100000 AS sort_order,
                    SUM(ISNULL(garn.Amount, 0)) AS Current_deduction_amount,
                    0 AS Ytd_deduction_amount,
                    0 AS is_negative_adjustment
          FROM      #tmpkeys
         INNER JOIN CapsPay.Ps_Deduction garn
            ON #tmpkeys.pay_sheet_id            = garn.Pay_Sheet_Id
           AND garn.Is_Deleted                  = 0
         INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn
            ON garn.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
          LEFT JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id    = eo_garn.Garnishment_Type_Id
           AND garn_type.Is_Deleted             = 0
         GROUP BY #tmpkeys.pay_sheet_id, garn_type.Garnishment_Type
         ORDER BY garn_type.Garnishment_Type;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.pay_sheet_id,
                          'DED',
                          garn_type.Garnishment_Type,
                          100000 AS sort_order,
                          0 AS Current_deduction_amount,
                          SUM(ISNULL(ded.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
		  FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   INNER JOIN            CapsPay.Ps_Deduction ded
            ON ded.Pay_Sheet_Id                     = tch.Pay_Sheet_Id
           AND ded.Is_Deleted                       = 0 
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
         INNER JOIN       CapsPay.Eo_Eor_Employee_Garnishment eor_garn
            ON eor_garn.Eor_Employee_Garnishment_Id = ded.Eor_Employee_Garnishment_Id
          LEFT OUTER JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id        = eor_garn.Garnishment_Type_Id
           AND garn_type.Is_Deleted                 = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
         WHERE            ded.Eor_Employee_Garnishment_Id IS NOT NULL
           AND            ded.Is_Deleted                         = 0
           AND            (   (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         OR   (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
         GROUP BY keys.pay_sheet_id, garn_type.Garnishment_Type,
                  tcadj.Is_Negative_Adjustment
         ORDER BY garn_type.Garnishment_Type;


        --  Deductions - trusts
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT      #tmpkeys.pay_sheet_id,
                    'DED' AS tx_type,
                    COALESCE(vendor.Vendor_Name, 'Trust Fund'),
                    400000 AS sort_order,
                    SUM(ISNULL(trust.Amount, 0)) AS Current_deduction_amount,
                    0 AS Ytd_deduction_amount,
                    0 AS is_negative_adjustment
          FROM      #tmpkeys
         INNER JOIN CapsPay.Ps_Deduction trust
            ON #tmpkeys.pay_sheet_id                  = trust.Pay_Sheet_Id
           AND trust.Is_Deleted                       = 0
         INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust
            ON trust.Eor_Employee_Minor_Trust_Fund_Id = eo_trust.Eor_Employee_Minor_Trust_Fund_Id
          LEFT JOIN CapsPay.Pr_Vendor vendor
            ON eo_trust.Pr_Vendor_Id                  = vendor.Pr_Vendor_Id
         GROUP BY #tmpkeys.pay_sheet_id, vendor.Vendor_Name
         ORDER BY vendor.Vendor_Name;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.pay_sheet_id,
                          'DED',
                          COALESCE(vendor.Vendor_Name, 'Trust Fund'),
                          100000 AS sort_order,
                          0 AS Current_deduction_amount,
                          SUM(ISNULL(trust.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
          FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   INNER JOIN            CapsPay.Ps_Deduction trust
            ON trust.Pay_Sheet_Id                       = tch.Pay_Sheet_Id
           AND trust.Is_Deleted                         = 0
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
        INNER JOIN       CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf
            ON eor_mtf.Eor_Employee_Minor_Trust_Fund_Id = trust.Eor_Employee_Minor_Trust_Fund_Id
          LEFT JOIN       CapsPay.Pr_Vendor vendor
            ON eor_mtf.Pr_Vendor_Id                     = vendor.Pr_Vendor_Id
          LEFT JOIN       CapsPay.Pr_Vendor vendor2
            ON eor_mtf.Pr_Vendor2_Id                    = vendor2.Pr_Vendor_Id
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
        WHERE            trust.Eor_Employee_Minor_Trust_Fund_Id IS NOT NULL
           AND            trust.Is_Deleted                       = 0
           AND            (   (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         OR   (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
         GROUP BY keys.pay_sheet_id, vendor.Vendor_Name,
                  tcadj.Is_Negative_Adjustment
         ORDER BY vendor.Vendor_Name;

        --  aggregate results before cross-Tab
        --  remove rows with 0 amount

        DELETE FROM #tmptx
         WHERE Current_deduction_amount = 0
           AND Ytd_deduction_amount     = 0;

        INSERT INTO #tmptxagg (pay_sheet_id,
                               tx_type,
                               tx_item,
                               pay_units,
                               hour_units,
                               sort_order,
                               Current_deduction_amount,
                               Ytd_deduction_amount,
                               pay_taxable_gross,
                               pay_nontaxable_gross,
                               pay_taxable_units,
                               pay_nontaxable_units,
                               hour_taxable_units,
                               hour_nontaxable_units)
        SELECT #tmptx.pay_sheet_id,
               tx_type,
               tx_item,
               SUM(#tmptx.pay_units) AS pay_units,
               SUM(hour_units) AS hour_units,
               sort_order,
               SUM(Current_deduction_amount) AS Current_deduction_amount,
               SUM(Ytd_deduction_amount) AS Ytd_deduction_amount,
               SUM(pay_taxable_gross) AS pay_taxable_gross,
               SUM(pay_nontaxable_gross) AS pay_nontaxable_gross,
               SUM(pay_taxable_units) AS pay_taxable_units,
               SUM(pay_nontaxable_units) AS pay_nontaxable_units,
               SUM(hour_taxable_units) AS hour_taxable_units,
               SUM(hour_nontaxable_units) AS hour_nontaxable_units
         FROM #tmptx
		  JOIN (select DISTINCT Pay_Sheet_Id FROM #tmp_gross_lines ) tcg ON tcg.Pay_Sheet_Id = #tmptx.pay_sheet_id 
		  --WHERE tx_item='California SDI - CA'
         GROUP BY #tmptx.pay_sheet_id,
                  tx_type,
                  tx_order,
                  tx_item,
                  sort_order
         ORDER BY tx_item;

        --  cross-tab
        --  work-around for issue with referencing temp table more than once in same query: clone the table
        SELECT TOP 0 *
          INTO #tmptxagg2
          FROM #tmptxagg;
        --SET IDENTITY_INSERT #tmptxagg2 ON

        INSERT INTO #tmptxagg2 (pay_sheet_id,
=======
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO

CREATE PROCEDURE [CapsPay].[rp_payroll_register_summary_YTD]@P_Office                 TINYINT,
                                                           @P_Client_Id              VARCHAR(Max),
                                                           @P_Project_Id             VARCHAR(Max),
                                                           @P_Client_Prod_Job_Num_Id INT,
                                                           @P_Invoice_Group_Id_From  BIGINT,
                                                           @P_Invoice_Group_Id_To    BIGINT,
                                                           @P_Invoice_Num_From       BIGINT,
                                                           @P_Invoice_Num_To         BIGINT,
                                                           @P_Batch_From             BIGINT,
                                                           @P_Batch_To               BIGINT,
                                                           @P_Ssn_From               VARCHAR(10),
                                                           @P_Ssn_To                 VARCHAR(10),
                                                           @P_Invoice_Date_From      DATE,
                                                           @P_Invoice_Date_To        DATE,
                                                           @P_Work_Date_From         DATE,
                                                           @P_Work_Date_To           DATE,
                                                           @P_Check_Date_From        DATE,
                                                           @P_Check_Date_To          DATE,
                                                           @P_Aggregate_By           VARCHAR(50),
                                                           @P_Eor_Id                 TINYINT,
                                                           @P_User_Id                INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(Max);

      BEGIN Try
          --  temp tables and variables
          
            DROP TABLE IF EXISTS #tmpkeys;
			DROP TABLE IF EXISTS Tmpkeys2;
			DROP TABLE IF EXISTS #tmptx;
			DROP TABLE IF EXISTS #tmptxagg;
			DROP TABLE IF EXISTS #tmptxagg2;
			DROP TABLE IF EXISTS #tmpctab;
			DROP TABLE IF EXISTS #tmp_client_id;
			DROP TABLE IF EXISTS #tmp_project_id;
			DROP TABLE IF EXISTS #tmp_gross_lines;

          CREATE TABLE #tmpkeys
            (
               pay_sheet_id BIGINT,
               PRIMARY KEY(pay_sheet_id)
            )

          CREATE TABLE #tmpctab
            (
               table_id              BIGINT IDENTITY,
               pay_sheet_id          BIGINT NOT NULL,
               rownum                BIGINT,
               pay_type_code         VARCHAR(50),
               pay_sort_order        VARCHAR(10),
               pay_cost_code         VARCHAR(100),
               pay_work_state        VARCHAR(20),
               pay_units             DECIMAL(18, 4),
               hour_units            DECIMAL(18, 4),
               pay_rate              DECIMAL(18, 4),
               Current_deduction_amount          DECIMAL(18, 2),
			   Ytd_deduction_amount              DECIMAL(18, 2),
               pay_taxable_gross     DECIMAL(18, 2),
               pay_nontaxable_gross  DECIMAL(18, 2),
               pay_taxable_units     DECIMAL(18, 2),
               pay_nontaxable_units  DECIMAL(18, 2),
               hour_taxable_units    DECIMAL(18, 2),
               hour_nontaxable_units DECIMAL(18, 2),
               ded_type_code         VARCHAR(100),
               ded_cost_code         VARCHAR(100),
               ded_amount            DECIMAL(18, 2),
               PRIMARY KEY(table_id)
            )

          CREATE TABLE #tmptx
            (
               table_id               BIGINT IDENTITY,
               pay_sheet_id           BIGINT,
               tx_type                VARCHAR(10),
               tx_order               BIGINT,
               rownum                 BIGINT NULL,
               tx_item                VARCHAR(100),
               work_state             VARCHAR(20),
               pay_units              DECIMAL(18, 4),
               hour_units             DECIMAL(18, 4),
               tx_rate                DECIMAL(18, 4),
               sort_order             INT,
               cost_code              VARCHAR(100),
               Current_deduction_amount          DECIMAL(18, 2),
			   Ytd_deduction_amount              DECIMAL(18, 2),
               pay_taxable_gross      DECIMAL(18, 2),
               pay_nontaxable_gross   DECIMAL(18, 2),
               pay_taxable_units      DECIMAL(18, 2),
               pay_nontaxable_units   DECIMAL(18, 2),
               hour_taxable_units     DECIMAL(18, 2),
               hour_nontaxable_units  DECIMAL(18, 2),
               is_negative_adjustment TINYINT,
               PRIMARY KEY(table_id)
            )

			CREATE TABLE #tmptxagg
            (
               id               BIGINT IDENTITY,
               pay_sheet_id           BIGINT,
               tx_type                VARCHAR(10),
               tx_order               BIGINT,
               rownum                 BIGINT NULL,
               tx_item                VARCHAR(100),
               work_state             VARCHAR(20),
               pay_units              DECIMAL(18, 4),
               hour_units             DECIMAL(18, 4),
               tx_rate                DECIMAL(18, 4),
               sort_order             INT,
               cost_code              VARCHAR(100),
               Current_deduction_amount          DECIMAL(18, 2),
			   Ytd_deduction_amount              DECIMAL(18, 2),
               pay_taxable_gross      DECIMAL(18, 2),
               pay_nontaxable_gross   DECIMAL(18, 2),
               pay_taxable_units      DECIMAL(18, 2),
               pay_nontaxable_units   DECIMAL(18, 2),
               hour_taxable_units     DECIMAL(18, 2),
               hour_nontaxable_units  DECIMAL(18, 2),
               is_negative_adjustment TINYINT,
               PRIMARY KEY(id)
            )
			DROP TABLE IF EXISTS #tmp_client_id
          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql
			DROP TABLE IF EXISTS #tmp_project_id
          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql
			DROP TABLE IF EXISTS #tmp_client_prod_job_num_id
          CREATE TABLE #tmp_client_prod_job_num_id
            (
               client_prod_job_num_id BIGINT
            )

        EXEC sp_executesql @Sql;
        DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
        CREATE TABLE #tmp_client_prod_job_num_id (client_prod_job_num_id BIGINT);

        SET @Sql
            = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
              + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        --  Grab the keys
        INSERT INTO #tmpkeys (pay_sheet_id,
                              Eor_Employee_Id)
        SELECT      ps.Pay_Sheet_Id,
                    emp.Eor_Employee_Id
          FROM      CapsPay.Pr_Invoice_Group ig
         INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id          = inv.Invoice_Group_Id
           AND inv.Is_Deleted               = 0
         INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id               = pb.Invoice_Id
           AND pb.Is_Deleted                = 0
         --  capture all invoices/batches when a single invoice number/batch is supplied            
         INNER JOIN CapsPay.Pr_Invoice inv2
            ON ig.Invoice_Group_Id          = inv2.Invoice_Group_Id
           AND inv2.Is_Deleted              = 0
         INNER JOIN CapsPay.Pa_Batch pb2
            ON inv2.Invoice_Id              = pb2.Invoice_Id
           AND pb2.Is_Deleted               = 0
         INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id          = ig.Invoice_Group_Id
           AND ig.Is_Deleted                = 0
         INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id              = tch.Pay_Sheet_Id
           AND tch.Is_Deleted               = 0
         INNER JOIN CapsPay.Cl_Project proj
            ON ig.Project_Id                = proj.Project_Id
           AND proj.Is_Deleted              = 0
         INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id                 = cl.Client_Id
           AND cl.Is_Deleted                = 0
         INNER JOIN CapsPay.Ax_Office office
            ON pb.Office_Id                 = office.Office_Id
           AND office.Is_Deleted            = 0
         INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON ps.Eor_Employee_Id           = emp.Eor_Employee_Id
           AND emp.Is_Deleted               = 0
         INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
            ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND emp_m.Is_Deleted             = 0
         WHERE      ig.Eor_Id                     = @P_Eor_Id
           AND      (   @P_Invoice_Group_Id_From IS NULL
                   OR   (ig.Invoice_Group_Id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
           AND      (   @P_Invoice_Num_From IS NULL
                   OR   (inv.Invoice_Num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
           AND      (   @P_Batch_From IS NULL
                   OR   (pb.Batch_Id BETWEEN @P_Batch_From AND @P_Batch_To))
           AND      (   @P_Ssn_From IS NULL
                   OR   (emp_m.SSN BETWEEN @P_Ssn_From AND @P_Ssn_To))
           AND      (   @P_Office IS NULL
                   OR   (office.Office_Id              = @P_Office))
           AND      (   @P_Client_Id IS NULL
                   OR   (cl.Client_Id IN ( SELECT * FROM #tmp_client_id )))
           AND      (   @P_Project_Id IS NULL
                   OR   (proj.Project_Id IN ( SELECT * FROM #tmp_project_id )))
           AND      (   @P_Client_Prod_Job_Num_Id IS NULL
                   OR   (proj.Job_Number IN ( SELECT * FROM #tmp_client_prod_job_num_id )))
           AND      (   @P_Invoice_Date_From IS NULL
                   OR   (ig.Pay_Date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
           AND      (   @P_Work_Date_From IS NULL
                   OR   (tch.Start_Of_Week BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
           AND      (   @P_Check_Date_From IS NULL
                   OR   (ps.Pay_Date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
           AND      (   ig.Is_Sent_To_Accounting       = 1
                   OR   (   (   @P_Invoice_Group_Id_From IS NOT NULL
                          AND   @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                       OR   (   @P_Invoice_Num_From IS NOT NULL
                          AND   @P_Invoice_Num_From        = @P_Invoice_Num_To)
                       OR   (   @P_Batch_From IS NOT NULL
                          AND   @P_Batch_From              = @P_Batch_To)))
           AND      ig.Is_Deleted                      = 0
         GROUP BY ps.Pay_Sheet_Id,
                  emp.Eor_Employee_Id;


        SELECT *
          INTO #tmp_gross_lines
          FROM (
                   --Gross
                   SELECT            tcg.Work_State,
                                     tch.Timecard_Header_Id,
=======
>>>>>>> afa647b826 (#17672 changed in sub-report SP)
                                     tcg.Pay_Type_Id,
                                     COALESCE(tcg.Tk1_Val, tcd.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tcg.Tk2_Val, tcd.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tcg.Tk3_Val, tcd.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tcg.Tk4_Val, tcd.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tcg.Tk5_Val, tcd.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tcg.G_Calc_Pay_Rate AS calc_rate,
                                     tcg.G_Hours AS pay_units,
                                     tcg.G_Gross AS pay_amount,
                                     tcg.Is_Taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.Tc_Timecard_Day tcd
                       ON tcd.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tcd.Is_Deleted            = 0
                    INNER JOIN       CapsPay.vw_Tc_Timecard_Gross tcg
                       ON tcg.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tcg.Timecard_Day_Id       = tcd.Timecard_Day_Id
                      AND tcg.Is_Deleted            = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted         = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id     = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted = 0
                   UNION ALL
                   --Hour card expenses with no timecard day
                   SELECT            tcg.Work_State,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
                                     tcg.Pay_Type_Id,
                                     COALESCE(tcg.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tcg.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tcg.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tcg.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tcg.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tcg.G_Calc_Pay_Rate AS calc_rate,
                                     tcg.G_Hours AS pay_units,
                                     tcg.G_Gross AS pay_amount,
                                     tcg.Is_Taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.vw_Tc_Timecard_Gross tcg
                       ON tcg.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tcg.Is_Deleted            = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted         = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id     = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted = 0
                      AND            tcg.Timecard_Day_Id IS NULL
                   --Expenses
                   UNION ALL
                   SELECT            loc.Loc_State AS work_state,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
                                     tce.Pay_Type_Id,
                                     COALESCE(tce.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tce.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tce.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tce.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tce.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tce.Expense_Rate AS calc_rate,
                                     tce.Expense_Quantity AS pay_units,
                                     tce.Expense_Amount AS pay_amount,
                                     tce.Is_Taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.vw_Tc_Expense tce
                       ON tce.Timecard_Header_Id       = tch.Timecard_Header_Id
                      AND tce.Is_Deleted               = 0
                    INNER JOIN       CapsPay.Cl_Project_Location proj_loc
                       ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                      AND proj_loc.Is_Deleted          = 0
                    INNER JOIN       CapsPay.Su_Location loc
                       ON loc.Location_Id              = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                      AND loc.Is_Deleted               = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted            = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id        = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted       = 0
                      AND            ISNULL(tch.Timecard_Type_Id, 0) != 5
                   --Other Pay
                   UNION ALL
                   SELECT            loc.Loc_State AS work_state,
                                     tch.Timecard_Header_Id,
									 tch.Pay_Sheet_Id,
                                     tco.Pay_Type_Id,
                                     COALESCE(tco.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
                                     COALESCE(tco.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
                                     COALESCE(tco.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
                                     COALESCE(tco.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
                                     COALESCE(tco.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
                                     tco.Other_Pay_Rate AS calc_rate,
                                     tco.Other_Pay_Quantity AS pay_units,
                                     tco.Other_Pay_Total_Gross AS pay_amount,
                                     Is_Taxable AS is_taxable
                     FROM            CapsPay.Tc_Timecard_Header tch
                    INNER JOIN       CapsPay.vw_Tc_Other_Pay tco
                       ON tco.Timecard_Header_Id       = tch.Timecard_Header_Id
                      AND tco.Is_Deleted               = 0
                    INNER JOIN       CapsPay.Cl_Project_Location proj_loc
                       ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                      AND proj_loc.Is_Deleted          = 0
                    INNER JOIN       CapsPay.Su_Location loc
                       ON loc.Location_Id              = proj_loc.Location_Id
                      AND loc.Is_Deleted               = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                       ON tch_tk.Timecard_Header_Id    = tch.Timecard_Header_Id
                      AND tch_tk.Is_Deleted            = 0
                    INNER JOIN       #tmpkeys
                       ON #tmpkeys.pay_sheet_id        = tch.Pay_Sheet_Id
                    WHERE            tch.Is_Deleted       = 0
                      AND            ISNULL(tch.Timecard_Type_Id, 0) != 5) AS a;

        --Transactions
        --Earnings - gross pay
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            work_state,
                            pay_units,
                            hour_units,
                            tx_rate,
                            sort_order,
                            cost_code,
                            Current_deduction_amount,
                            pay_taxable_gross,
                            pay_nontaxable_gross,
                            pay_taxable_units,
                            pay_nontaxable_units,
                            hour_taxable_units,
                            hour_nontaxable_units,
                            is_negative_adjustment)
        SELECT            0,
                          'PAY' AS tx_type,
                          pt.Description AS tx_item,
                          tcg.Work_State,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 0 THEN ISNULL(tcg.pay_units, 0)
                                   ELSE 0 END) AS pay_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 1 THEN ISNULL(tcg.pay_units, 0)
                                   ELSE 0 END) AS hour_units,
                          tcg.calc_rate AS tx_rate,
                          pt.Sort_Order AS sort_order,
                          CONCAT(
                              ISNULL((tcg.tk1_val), ''),
                              CASE
                                   WHEN ISNULL((tcg.tk2_val), '') > '' THEN CONCAT('.', tcg.tk2_val)
                                   ELSE '' END,
                              CASE
                                   WHEN ISNULL((tcg.tk3_val), '') > '' THEN CONCAT('.', tcg.tk3_val)
                                   ELSE '' END,
                              CASE
                                   WHEN ISNULL((tcg.tk4_val), '') > '' THEN CONCAT('.', tcg.tk4_val)
                                   ELSE '' END,
                              CASE
                                   WHEN ISNULL((tcg.tk5_val), '') > '' THEN CONCAT('.', tcg.tk5_val)
                                   ELSE '' END) AS cost_code,
                          SUM(tcg.pay_amount) AS Current_deduction_amount,
                          SUM(CASE
                                   WHEN  ISNULL(tcg.Is_Taxable, 1) = 1 THEN tcg.pay_amount
                                   ELSE 0 END) AS pay_taxable_gross,
                          SUM(CASE
                                   WHEN  ISNULL(tcg.Is_Taxable, 1) = 0 THEN tcg.pay_amount
                                   ELSE 0 END) AS pay_nontaxable_gross,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 0 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS pay_taxable_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 0 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS pay_nontaxable_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 1 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS hour_taxable_units,
                          SUM(CASE
                                   WHEN  pt.Is_Show_Hours = 1 THEN CASE
                                                                        WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN tcg.pay_units
                                                                        ELSE 0 END
                                   ELSE 0 END) AS hour_nontaxable_units,
                          tcha.Is_Negative_Adjustment
          FROM            #tmp_gross_lines tcg
         INNER JOIN       CapsPay.Tc_Timecard_Header tch
            ON tcg.Timecard_Header_Id  = tch.Timecard_Header_Id
           AND tch.Is_Deleted          = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted         = 0
          LEFT JOIN       CapsPay.Pr_Pay_Type pt
            ON tcg.Pay_Type_Id         = pt.Pay_Type_Id
         GROUP BY tcg.Work_State,
                  pt.Sort_Order,
                  pt.Description,
                  tcg.Work_State,
                  tcg.calc_rate,
                  CONCAT(
                      ISNULL((tcg.tk1_val), ''),
                      CASE
                           WHEN ISNULL((tcg.tk2_val), '') > '' THEN CONCAT('.', tcg.tk2_val)
                           ELSE '' END,
                      CASE
                           WHEN ISNULL((tcg.tk3_val), '') > '' THEN CONCAT('.', tcg.tk3_val)
                           ELSE '' END,
                      CASE
                           WHEN ISNULL((tcg.tk4_val), '') > '' THEN CONCAT('.', tcg.tk4_val)
                           ELSE '' END,
                      CASE
                           WHEN ISNULL((tcg.tk5_val), '') > '' THEN CONCAT('.', tcg.tk5_val)
                           ELSE '' END),
                  tcha.Is_Negative_Adjustment
         ORDER BY pt.Sort_Order,
                  pt.Description,
                  tcg.Work_State,
                  tcg.calc_rate,
                  tcha.Is_Negative_Adjustment;

        --  Deductions - employee tax
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            #tmpkeys.pay_sheet_id,
                          'DED',
                          CASE
                               WHEN ISNULL((emp_tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', emp_tax.State)
                               ELSE taxType.Description END AS tx_item,
                          taxType.Sort_Order AS sort_order,
                          SUM(ISNULL(emp_tax.Amount, 0)) AS Current_deduction_amount,
                          0 AS Ytd_deduction_amount,
                          tcha.Is_Negative_Adjustment AS is_negative_adjustment
          FROM            #tmpkeys
         INNER JOIN       CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id           = #tmpkeys.pay_sheet_id
           AND tch.Is_Deleted             = 0
         INNER JOIN       CapsPay.Ps_Eor_Tax emp_tax
            ON emp_tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND emp_tax.Is_Employee_Tax    = 1
           AND emp_tax.Is_Deleted         = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id    = tch.Timecard_Header_Id
           AND tcha.Is_Deleted            = 0
         INNER JOIN       CapsPay.Pr_Tax_Type taxType
            ON emp_tax.Tax_Type_Id        = taxType.Tax_Type_Id
           AND taxType.Is_Deleted         = 0
         GROUP BY #tmpkeys.pay_sheet_id, CASE
                       WHEN ISNULL((emp_tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', emp_tax.State)
                       ELSE taxType.Description END,
                  taxType.Sort_Order,
                  tcha.Is_Negative_Adjustment
         ORDER BY taxType.Sort_Order,
                  tx_item;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.Pay_Sheet_Id,
                          'DED',
                          CASE
                               WHEN ISNULL((tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', tax.State)
                               ELSE taxType.Description END AS tx_item,
                          taxType.Sort_Order AS sort_order,
                          0 AS Current_deduction_amount,
						SUM(  ISNULL(tax.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
	FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   JOIN            CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tax.Is_Deleted           = 0 
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
         INNER JOIN       CapsPay.Pr_Tax_Type taxType
            ON tax.Tax_Type_Id          = taxType.Tax_Type_Id
           AND taxType.Is_Deleted       = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
         WHERE             tax.Is_Employee_Tax                    = 1 
           AND          (    (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         
						 OR (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
			       GROUP BY  keys.Pay_Sheet_Id, CASE
                       WHEN ISNULL((tax.State), '') != '' THEN CONCAT(taxType.Description, ' - ', tax.State)
                       ELSE taxType.Description END,
                  taxType.Sort_Order,
                  tcadj.Is_Negative_Adjustment
         ORDER BY taxType.Sort_Order,
                  tx_item;

   --  Deductions - regular
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            #tmpkeys.pay_sheet_id,
                          'DED',
                          ded_type.Description,
                          10000,
                          SUM(ISNULL(ded.Amount, 0)) AS Current_deduction_amount,
                          0 AS Ytd_deduction_amount,
                          tcha.Is_Negative_Adjustment AS is_negative_adjustment
          FROM            #tmpkeys
         INNER JOIN       CapsPay.Tc_Timecard_Header tch
            ON #tmpkeys.pay_sheet_id   = tch.Pay_Sheet_Id
           AND tch.Is_Deleted          = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted         = 0
         INNER JOIN       CapsPay.Tc_Timecard_Deduction ded
            ON tch.Timecard_Header_Id  = ded.Timecard_Header_Id
           AND ded.Is_Deleted          = 0
           AND ded.Is_Not_Taken        = 0
         INNER JOIN       CapsPay.Pr_Deduction_Type ded_type
            ON ded.Deduction_Type_Id   = ded_type.Deduction_Type_Id
         GROUP BY #tmpkeys.pay_sheet_id, ded_type.Description,
                  tcha.Is_Negative_Adjustment
         ORDER BY ded_type.Description;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.pay_sheet_id,
                          'DED',
                          dedType.Description,
                          10000,
<<<<<<< HEAD
						  0 AS Current_deduction_amount,
                          SUM(ISNULL(ded.amount, 0)) AS Ytd_deduction_amount,
						  tcadj.Is_Negative_Adjustment AS is_negative_adjustment
                  FROM     CapsPay.Tc_Timecard_Deduction ded
				  INNER JOIN Capspay.Tc_timecard_header tch ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
                                                               AND Tch.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Tch.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet.Invoice_group_id = Sheet_ig.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
				  INNER JOIN      Capspay.Pr_Deduction_Type dedType ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
                                                         AND dedType.is_deleted = 0
			      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
					AND tcadj.Is_Deleted=0
                  WHERE      Ps.Pay_sheet_id=@V_Pay_Sheet_Id 
                             AND ded.Is_deleted = 0
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))

                  GROUP      BY
                   dedtype.description,
				   tcadj.Is_Negative_Adjustment
          ORDER           BY
            dedtype.DESCRIPTION
        


          --  Deductions - garnishments
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       Current_deduction_amount,
					   Ytd_deduction_amount,
                       is_negative_adjustment)
          SELECT     0,
                     'DED' AS tx_type,
                     garn_type.garnishment_type,
                     100000 AS sort_order,
                     SUM(ISNULL(garn.amount, 0)) AS Current_deduction_amount,
					 0 AS Ytd_deduction_amount,
                     0 AS is_negative_adjustment
          FROM       #tmpkeys
          INNER JOIN Capspay.Ps_Deduction garn ON #tmpkeys.pay_sheet_id = garn.pay_sheet_id
                                                  AND garn.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
          LEFT JOIN  Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eo_garn.garnishment_type_id
                                                              AND garn_type.is_deleted = 0
          GROUP      BY
            garn_type.garnishment_type
          ORDER      BY
            garn_type.garnishment_type
			
			          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       Current_deduction_amount,
					   Ytd_deduction_amount,
                       is_negative_adjustment)
			SELECT          0,
                          'DED',
                          garn_type.garnishment_type,
						  100000 AS sort_order,
						  0 AS Current_deduction_amount,
                          SUM(ISNULL(ded.amount, 0)) AS Ytd_deduction_amount,
						  tcadj.Is_Negative_Adjustment AS is_negative_adjustment
                  FROM     CapsPay.Ps_Deduction ded
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = ded.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
				  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id AND tch.Is_Deleted=0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet.Invoice_group_id = Sheet_ig.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
				  INNER JOIN      Capspay.Eo_eor_employee_garnishment eor_garn ON Eor_garn.Eor_employee_garnishment_id = ded.Eor_employee_garnishment_id
				  LEFT OUTER JOIN Capspay.Pr_garnishment_type garn_type ON Garn_type.Garnishment_type_id = Eor_garn.Garnishment_type_id
                                                               AND Garn_type.Is_deleted = 0
			      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
					AND tcadj.Is_Deleted=0
                  WHERE     Ded.Eor_employee_garnishment_id IS NOT NULL
                                  AND Ps.Pay_sheet_id=@V_Pay_Sheet_Id 
                             AND ded.Is_deleted = 0
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))

                  GROUP      BY
                   garn_type.garnishment_type,
				   tcadj.Is_Negative_Adjustment
          ORDER           BY
            garn_type.garnishment_type


          --  Deductions - trusts
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       Current_deduction_amount,
					   Ytd_deduction_amount,
                       is_negative_adjustment)
          SELECT     0,
                     'DED' AS tx_type,
                     COALESCE(vendor.vendor_name, 'Trust Fund'),
                     400000 AS sort_order,
                     SUM(ISNULL(trust.amount, 0)) AS Current_deduction_amount,
					 0 AS Ytd_deduction_amount,
                     0 AS is_negative_adjustment
          FROM       #tmpkeys
          INNER JOIN Capspay.Ps_Deduction trust ON #tmpkeys.pay_sheet_id = trust.pay_sheet_id
                                                   AND trust.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
          LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
          GROUP      BY
            vendor.vendor_name
          ORDER      BY
            vendor.vendor_name
			
			INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       Current_deduction_amount,
					   Ytd_deduction_amount,
                       is_negative_adjustment)
SELECT          0,
                          'DED',
                          COALESCE(vendor.vendor_name, 'Trust Fund'),
						  100000 AS sort_order,
						  0 AS Current_deduction_amount,
                          SUM(ISNULL(trust.amount, 0)) AS Ytd_deduction_amount,
						  tcadj.Is_Negative_Adjustment AS is_negative_adjustment
                  FROM     CapsPay.Ps_Deduction trust
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON sheet.Pay_Sheet_Id = trust.Pay_Sheet_Id
                                                           AND Sheet.Is_deleted = 0
				  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id AND tch.Is_Deleted=0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet.Invoice_group_id = Sheet_ig.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
				  INNER JOIN Capspay.Eo_eor_employee_minor_trust_fund eor_mtf ON Eor_mtf.Eor_employee_minor_trust_fund_id = trust.Eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_vendor vendor ON Eor_mtf.Pr_vendor_id = Vendor.Pr_vendor_id
      LEFT JOIN  Capspay.Pr_vendor vendor2 ON Eor_mtf.Pr_vendor2_id = Vendor2.Pr_vendor_id
LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
					AND tcadj.Is_Deleted=0
                  WHERE     trust.Eor_employee_minor_trust_fund_id IS NOT NULL
                              AND Ps.Pay_sheet_id=@V_Pay_Sheet_Id 
                             AND trust.Is_deleted = 0
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))

                  GROUP      BY
                   vendor.vendor_name,
				   tcadj.Is_Negative_Adjustment
          ORDER           BY
            vendor.vendor_name
			
   --  aggregate results before cross-Tab
          --  remove rows with 0 amount

		   DELETE FROM #tmptx
          WHERE  Current_deduction_amount = 0 AND Ytd_deduction_amount=0

         INSERT INTO #tmptxagg (pay_sheet_id,
>>>>>>> aa7d438af9 (#17672 created new jrxml and SP)
                                tx_type,
                                tx_order,
                                rownum,
                                tx_item,
                                work_state,
                                pay_units,
                                hour_units,
                                tx_rate,
                                sort_order,
                                cost_code,
                                Current_deduction_amount,
                                Ytd_deduction_amount,
                                pay_taxable_gross,
                                pay_nontaxable_gross,
                                pay_taxable_units,
                                pay_nontaxable_units,
                                hour_taxable_units,
<<<<<<< HEAD
                                hour_nontaxable_units)
        SELECT pay_sheet_id,
               tx_type,
               tx_order,
               rownum,
               tx_item,
               work_state,
               pay_units,
               hour_units,
               tx_rate,
               sort_order,
               cost_code,
               Current_deduction_amount,
               Ytd_deduction_amount,
               pay_taxable_gross,
               pay_nontaxable_gross,
               pay_taxable_units,
               pay_nontaxable_units,
               hour_taxable_units,
               hour_nontaxable_units
          FROM #tmptxagg;

        SET IDENTITY_INSERT #tmptxagg2 OFF;

        --  now we can create a sequence number within the pay sheet
        UPDATE      #tmptxagg
           SET      rownum = tmp2.rno
          FROM      #tmptxagg
         INNER JOIN (   SELECT id AS id,
                               ROW_NUMBER() OVER (PARTITION BY pay_sheet_id, tx_type ORDER BY id) AS rno
                          FROM #tmptxagg2) tmp2
            ON tmp2.id = #tmptxagg.id;

        UPDATE      #tmptxagg2
           SET      rownum = tmp2.rno
          FROM      #tmptxagg2
         INNER JOIN (   SELECT id AS id,
                               ROW_NUMBER() OVER (PARTITION BY pay_sheet_id, tx_type ORDER BY id) AS rno
                          FROM #tmptxagg) tmp2
            ON tmp2.id = #tmptxagg2.id;

        --  create cross-tab result set (Pay and Ded items side-by-side)
        INSERT #tmpctab (pay_sheet_id,
                         rownum)
        SELECT      t1.pay_sheet_id,
                    COALESCE(t1.rownum, t2.rownum) AS sequence
          FROM      #tmptxagg t1
          LEFT JOIN #tmptxagg2 t2
            ON t1.pay_sheet_id = t2.pay_sheet_id
           AND t1.rownum       = t2.rownum
         GROUP BY t1.pay_sheet_id,
                  COALESCE(t1.rownum, t2.rownum);

        UPDATE      tr
           SET      pay_type_code = t1.tx_item,
                    pay_work_state = t1.work_state,
                    pay_cost_code = t1.cost_code,
                    pay_units = t1.pay_units,
                    hour_units = t1.hour_units,
                    pay_rate = t1.tx_rate,
                    pay_amount = t1.Current_deduction_amount,
                    pay_taxable_gross = t1.pay_taxable_gross,
                    pay_nontaxable_gross = t1.pay_nontaxable_gross,
                    pay_taxable_units = t1.pay_taxable_units,
                    pay_nontaxable_units = t1.pay_nontaxable_units,
                    hour_taxable_units = t1.hour_taxable_units,
                    hour_nontaxable_units = t1.hour_nontaxable_units
          FROM      #tmpctab tr
         INNER JOIN #tmptxagg t1
            ON tr.pay_sheet_id = t1.pay_sheet_id
           AND tr.rownum       = t1.rownum
         WHERE      t1.tx_type = 'PAY';

        UPDATE      tr
           SET      ded_type_code = T1.tx_item,
                    ded_cost_code = T1.cost_code,
                    Curr_ded_amount = T1.Current_deduction_amount,
                    Ytd_ded_amount = T1.Ytd_deduction_amount
          FROM      #tmpctab tr
         INNER JOIN #tmptxagg T1
            ON tr.pay_sheet_id = T1.pay_sheet_id
           AND tr.rownum       = T1.rownum
         WHERE      T1.tx_type = 'DED';

        --  final resultset
        SELECT #tmpctab.pay_sheet_id AS idpay_sheet,
               #tmpctab.pay_type_code,
               #tmpctab.pay_work_state,
               #tmpctab.pay_cost_code,
               #tmpctab.pay_units,
               #tmpctab.hour_units,
               #tmpctab.pay_rate,
               #tmpctab.pay_amount,
               #tmpctab.pay_taxable_gross,
               #tmpctab.pay_nontaxable_gross,
               #tmpctab.pay_taxable_units,
               #tmpctab.pay_nontaxable_units,
               #tmpctab.hour_taxable_units,
               #tmpctab.hour_nontaxable_units,
               #tmpctab.ded_type_code,
               #tmpctab.ded_cost_code,
               #tmpctab.Curr_ded_amount,
               Ytd_ded_amount
          FROM #tmpctab
         ORDER BY #tmpctab.rownum;
		 
    END TRY
    BEGIN CATCH
        SELECT ERROR_LINE(),
               ERROR_MESSAGE();
    END CATCH;

--  temp tables and variables

DROP TABLE IF EXISTS #tmpkeys;
DROP TABLE IF EXISTS Tmpkeys2;
DROP TABLE IF EXISTS #tmptx;
DROP TABLE IF EXISTS #tmptxagg;
DROP TABLE IF EXISTS #tmptxagg2;
DROP TABLE IF EXISTS #tmpctab;
DROP TABLE IF EXISTS #tmp_client_id;
DROP TABLE IF EXISTS #tmp_project_id;
DROP TABLE IF EXISTS #tmp_gross_lines;

END;
=======
                                hour_nontaxable_units,
                                is_negative_adjustment)
          SELECT  
                       pay_sheet_id,
                       tx_type,
                       tx_order,
                       rownum,
                       tx_item,
                       work_state,
                       pay_units,
                       hour_units,
                       tx_rate,
                       sort_order,
                       cost_code,
                       SUM(Current_deduction_amount) AS Current_deduction_amount,
                       SUM(Ytd_deduction_amount) AS Ytd_deduction_amount,
                       pay_taxable_gross,
                       pay_nontaxable_gross,
                       pay_taxable_units,
                       pay_nontaxable_units,
                       hour_taxable_units,
                       hour_nontaxable_units,
                       is_negative_adjustment
          FROM   #tmptx
		  GROUP BY pay_sheet_id,
                       tx_type,
                       tx_order,
                       rownum,
                       tx_item,
                       work_state,
                       pay_units,
                       hour_units,
                       tx_rate,
                       sort_order,
                       cost_code,
                       pay_taxable_gross,
                       pay_nontaxable_gross,
                       pay_taxable_units,
                       pay_nontaxable_units,
                       hour_taxable_units,
                       hour_nontaxable_units,
                       is_negative_adjustment
					   ORDER BY tx_item

          INSERT INTO #tmptxagg
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       pay_units,
                       hour_units,
                       sort_order,
                       Current_deduction_amount,
					   Ytd_deduction_amount,
                       pay_taxable_gross,
                       pay_nontaxable_gross,
                       pay_taxable_units,
                       pay_nontaxable_units,
                       hour_taxable_units,
                       hour_nontaxable_units)
          SELECT pay_sheet_id,
                 tx_type,
                 tx_item,
                 SUM(pay_units) AS pay_units,
                 SUM(hour_units) AS hour_units,
                 sort_order,
                 SUM(Current_deduction_amount) AS Current_deduction_amount,
				 SUM(Ytd_deduction_amount) AS Ytd_deduction_amount,
                 SUM(pay_taxable_gross) AS pay_taxable_gross,
                 SUM(pay_nontaxable_gross) AS pay_nontaxable_gross,
                 SUM(pay_taxable_units) AS pay_taxable_units,
                 SUM(pay_nontaxable_units) AS pay_nontaxable_units,
                 SUM(hour_taxable_units) AS hour_taxable_units,
                 SUM(hour_nontaxable_units) AS hour_nontaxable_units
          FROM   #tmptx
          GROUP  BY
            pay_sheet_id,
            tx_type,
            tx_order,
            tx_item,
            sort_order
          ORDER  BY
            sort_order,
            tx_item

          --  cross-tab
          --  work-around for issue with referencing temp table more than once in same query: clone the table
          SELECT TOP 0 *
          INTO   #tmptxagg2
          FROM   #tmptxagg
          --SET IDENTITY_INSERT #tmptxagg2 ON

          INSERT INTO #tmptxagg2
                      (pay_sheet_id,
                       tx_type,
                       tx_order,
                       rownum,
                       tx_item,
                       work_state,
                       pay_units,
                       hour_units,
                       tx_rate,
                       sort_order,
                       cost_code,
                       Current_deduction_amount,
					   Ytd_deduction_amount,
                       pay_taxable_gross,
                       pay_nontaxable_gross,
                       pay_taxable_units,
                       pay_nontaxable_units,
                       hour_taxable_units,
                       hour_nontaxable_units)
          SELECT pay_sheet_id,
                 tx_type,
                 tx_order,
                 rownum,
                 tx_item,
                 work_state,
                 pay_units,
                 hour_units,
                 tx_rate,
                 sort_order,
                 cost_code,
                 Current_deduction_amount,
				 Ytd_deduction_amount,
                 pay_taxable_gross,
                 pay_nontaxable_gross,
                 pay_taxable_units,
                 pay_nontaxable_units,
                 hour_taxable_units,
                 hour_nontaxable_units
          FROM   #tmptxagg

          SET IDENTITY_INSERT #tmptxagg2 OFF
=======
                          0 AS Current_deduction_amount,
                          SUM(ISNULL(ded.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
         FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   JOIN            CapsPay.Tc_Timecard_Deduction ded
            ON  ded.Timecard_Header_Id = tch.Timecard_Header_Id
           AND ded.Is_Deleted           = 0 
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
         INNER JOIN           CapsPay.Pr_Deduction_Type dedType
            ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
           AND dedType.Is_Deleted        = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
         WHERE            ded.Is_Deleted              = 0
           AND            (   (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         OR   (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
         GROUP BY keys.pay_sheet_id, dedType.Description,
                  tcadj.Is_Negative_Adjustment
         ORDER BY dedType.Description;
		
>>>>>>> e228fe5fa2 (#17672 changed for YTD in adjustment)
		 
        --  Deductions - garnishments
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT      #tmpkeys.pay_sheet_id,,
=======
>>>>>>> 6cdf3db6db (#17672 changed in SP)
                    'DED' AS tx_type,
                    garn_type.Garnishment_Type,
                    100000 AS sort_order,
                    SUM(ISNULL(garn.Amount, 0)) AS Current_deduction_amount,
                    0 AS Ytd_deduction_amount,
                    0 AS is_negative_adjustment
          FROM      #tmpkeys
         INNER JOIN CapsPay.Ps_Deduction garn
            ON #tmpkeys.pay_sheet_id            = garn.Pay_Sheet_Id
           AND garn.Is_Deleted                  = 0
         INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn
            ON garn.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
          LEFT JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id    = eo_garn.Garnishment_Type_Id
           AND garn_type.Is_Deleted             = 0
         GROUP BY #tmpkeys.pay_sheet_id, garn_type.Garnishment_Type
         ORDER BY garn_type.Garnishment_Type;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.pay_sheet_id,
                          'DED',
                          garn_type.Garnishment_Type,
                          100000 AS sort_order,
                          0 AS Current_deduction_amount,
                          SUM(ISNULL(ded.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
		  FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   INNER JOIN            CapsPay.Ps_Deduction ded
            ON ded.Pay_Sheet_Id                     = tch.Pay_Sheet_Id
           AND ded.Is_Deleted                       = 0 
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
         INNER JOIN       CapsPay.Eo_Eor_Employee_Garnishment eor_garn
            ON eor_garn.Eor_Employee_Garnishment_Id = ded.Eor_Employee_Garnishment_Id
          LEFT OUTER JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id        = eor_garn.Garnishment_Type_Id
           AND garn_type.Is_Deleted                 = 0
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
         WHERE            ded.Eor_Employee_Garnishment_Id IS NOT NULL
           AND            ded.Is_Deleted                         = 0
           AND            (   (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         OR   (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
         GROUP BY keys.pay_sheet_id, garn_type.Garnishment_Type,
                  tcadj.Is_Negative_Adjustment
         ORDER BY garn_type.Garnishment_Type;


        --  Deductions - trusts
        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT      #tmpkeys.pay_sheet_id,
                    'DED' AS tx_type,
                    COALESCE(vendor.Vendor_Name, 'Trust Fund'),
                    400000 AS sort_order,
                    SUM(ISNULL(trust.Amount, 0)) AS Current_deduction_amount,
                    0 AS Ytd_deduction_amount,
                    0 AS is_negative_adjustment
          FROM      #tmpkeys
         INNER JOIN CapsPay.Ps_Deduction trust
            ON #tmpkeys.pay_sheet_id                  = trust.Pay_Sheet_Id
           AND trust.Is_Deleted                       = 0
         INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust
            ON trust.Eor_Employee_Minor_Trust_Fund_Id = eo_trust.Eor_Employee_Minor_Trust_Fund_Id
          LEFT JOIN CapsPay.Pr_Vendor vendor
            ON eo_trust.Pr_Vendor_Id                  = vendor.Pr_Vendor_Id
         GROUP BY #tmpkeys.pay_sheet_id, vendor.Vendor_Name
         ORDER BY vendor.Vendor_Name;

        INSERT INTO #tmptx (pay_sheet_id,
                            tx_type,
                            tx_item,
                            sort_order,
                            Current_deduction_amount,
                            Ytd_deduction_amount,
                            is_negative_adjustment)
        SELECT            keys.pay_sheet_id,
                          'DED',
                          COALESCE(vendor.Vendor_Name, 'Trust Fund'),
                          100000 AS sort_order,
                          0 AS Current_deduction_amount,
                          SUM(ISNULL(trust.Amount, 0)) AS Ytd_deduction_amount,
                          tcadj.Is_Negative_Adjustment AS is_negative_adjustment
          FROM            #tmpkeys keys
          JOIN            CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id    = keys.Eor_Employee_Id
           AND sheet.Is_Deleted         = 0
          JOIN            CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id         = sheet.Pay_Sheet_Id
           AND tch.Is_Deleted           = 0
		   INNER JOIN            CapsPay.Ps_Deduction trust
            ON trust.Pay_Sheet_Id                       = tch.Pay_Sheet_Id
           AND trust.Is_Deleted                         = 0
         INNER JOIN       CapsPay.Ps_Pay_Sheet ps
            ON keys.Pay_Sheet_Id       = ps.Pay_Sheet_Id
           AND ps.Is_Deleted         = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND sheet_ig.Is_Deleted      = 0
         INNER JOIN       CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id      = sheet.Invoice_Group_Id
           AND ig.Is_Deleted            = 0
        INNER JOIN       CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf
            ON eor_mtf.Eor_Employee_Minor_Trust_Fund_Id = trust.Eor_Employee_Minor_Trust_Fund_Id
          LEFT JOIN       CapsPay.Pr_Vendor vendor
            ON eor_mtf.Pr_Vendor_Id                     = vendor.Pr_Vendor_Id
          LEFT JOIN       CapsPay.Pr_Vendor vendor2
            ON eor_mtf.Pr_Vendor2_Id                    = vendor2.Pr_Vendor_Id
          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj
            ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcadj.Is_Deleted         = 0
        WHERE            trust.Eor_Employee_Minor_Trust_Fund_Id IS NOT NULL
           AND            trust.Is_Deleted                       = 0
           AND            (   (   ps.Pay_Sheet_Id                <> sheet.Pay_Sheet_Id
                            AND   sheet_ig.Is_Finalized          = 1
                            AND   sheet_ig.Finalized_Date        >= ig.Finalized_Date
                            AND   YEAR(ig.Finalized_Date)        = YEAR(sheet_ig.Finalized_Date)
                            AND   ps.Pay_Date                    >= sheet.Pay_Date)
                         OR   (ps.Pay_Sheet_Id                   = sheet.Pay_Sheet_Id)
                        AND   ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0))
         GROUP BY keys.pay_sheet_id, vendor.Vendor_Name,
                  tcadj.Is_Negative_Adjustment
         ORDER BY vendor.Vendor_Name;

        --  aggregate results before cross-Tab
        --  remove rows with 0 amount

        DELETE FROM #tmptx
         WHERE Current_deduction_amount = 0
           AND Ytd_deduction_amount     = 0;

        INSERT INTO #tmptxagg (pay_sheet_id,
                               tx_type,
                               tx_item,
                               pay_units,
                               hour_units,
                               sort_order,
                               Current_deduction_amount,
                               Ytd_deduction_amount,
                               pay_taxable_gross,
                               pay_nontaxable_gross,
                               pay_taxable_units,
                               pay_nontaxable_units,
                               hour_taxable_units,
                               hour_nontaxable_units)
        SELECT #tmptx.pay_sheet_id,
               tx_type,
               tx_item,
               SUM(#tmptx.pay_units) AS pay_units,
               SUM(hour_units) AS hour_units,
               sort_order,
               SUM(Current_deduction_amount) AS Current_deduction_amount,
               SUM(Ytd_deduction_amount) AS Ytd_deduction_amount,
               SUM(pay_taxable_gross) AS pay_taxable_gross,
               SUM(pay_nontaxable_gross) AS pay_nontaxable_gross,
               SUM(pay_taxable_units) AS pay_taxable_units,
               SUM(pay_nontaxable_units) AS pay_nontaxable_units,
               SUM(hour_taxable_units) AS hour_taxable_units,
               SUM(hour_nontaxable_units) AS hour_nontaxable_units
         FROM #tmptx
		  JOIN (select DISTINCT Pay_Sheet_Id FROM #tmp_gross_lines ) tcg ON tcg.Pay_Sheet_Id = #tmptx.pay_sheet_id 
		  --WHERE tx_item='California SDI - CA'
         GROUP BY #tmptx.pay_sheet_id,
                  tx_type,
                  tx_order,
                  tx_item,
                  sort_order
         ORDER BY tx_item;

        --  cross-tab
        --  work-around for issue with referencing temp table more than once in same query: clone the table
        SELECT TOP 0 *
          INTO #tmptxagg2
          FROM #tmptxagg;
        --SET IDENTITY_INSERT #tmptxagg2 ON

        INSERT INTO #tmptxagg2 (pay_sheet_id,
                                tx_type,
                                tx_order,
                                rownum,
                                tx_item,
                                work_state,
                                pay_units,
                                hour_units,
                                tx_rate,
                                sort_order,
                                cost_code,
                                Current_deduction_amount,
                                Ytd_deduction_amount,
                                pay_taxable_gross,
                                pay_nontaxable_gross,
                                pay_taxable_units,
                                pay_nontaxable_units,
                                hour_taxable_units,
                                hour_nontaxable_units)
        SELECT pay_sheet_id,
               tx_type,
               tx_order,
               rownum,
               tx_item,
               work_state,
               pay_units,
               hour_units,
               tx_rate,
               sort_order,
               cost_code,
               Current_deduction_amount,
               Ytd_deduction_amount,
               pay_taxable_gross,
               pay_nontaxable_gross,
               pay_taxable_units,
               pay_nontaxable_units,
               hour_taxable_units,
               hour_nontaxable_units
          FROM #tmptxagg;

        SET IDENTITY_INSERT #tmptxagg2 OFF;

        --  now we can create a sequence number within the pay sheet
        UPDATE      #tmptxagg
           SET      rownum = tmp2.rno
          FROM      #tmptxagg
         INNER JOIN (   SELECT id AS id,
                               ROW_NUMBER() OVER (PARTITION BY pay_sheet_id, tx_type ORDER BY id) AS rno
                          FROM #tmptxagg2) tmp2
            ON tmp2.id = #tmptxagg.id;

        UPDATE      #tmptxagg2
           SET      rownum = tmp2.rno
          FROM      #tmptxagg2
         INNER JOIN (   SELECT id AS id,
                               ROW_NUMBER() OVER (PARTITION BY pay_sheet_id, tx_type ORDER BY id) AS rno
                          FROM #tmptxagg) tmp2
            ON tmp2.id = #tmptxagg2.id;

        --  create cross-tab result set (Pay and Ded items side-by-side)
        INSERT #tmpctab (pay_sheet_id,
                         rownum)
        SELECT      t1.pay_sheet_id,
                    COALESCE(t1.rownum, t2.rownum) AS sequence
          FROM      #tmptxagg t1
          LEFT JOIN #tmptxagg2 t2
            ON t1.pay_sheet_id = t2.pay_sheet_id
           AND t1.rownum       = t2.rownum
         GROUP BY t1.pay_sheet_id,
                  COALESCE(t1.rownum, t2.rownum);

<<<<<<< HEAD
          UPDATE tr
          SET    pay_type_code = t1.tx_item,
                 pay_work_state = t1.work_state,
                 pay_cost_code = t1.cost_code,
                 pay_units = t1.pay_units,
                 hour_units = t1.hour_units,
                 pay_rate = t1.tx_rate,
                 Current_deduction_amount = t1.Current_deduction_amount,
				 Ytd_deduction_amount=t1.Ytd_deduction_amount,
                 pay_taxable_gross = t1.pay_taxable_gross,
                 pay_nontaxable_gross = t1.pay_nontaxable_gross,
                 pay_taxable_units = t1.pay_taxable_units,
                 pay_nontaxable_units = t1.pay_nontaxable_units,
                 hour_taxable_units = t1.hour_taxable_units,
                 hour_nontaxable_units = t1.hour_nontaxable_units
          FROM   #tmpctab tr
          INNER JOIN #tmptxagg t1
          ON  tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
          WHERE t1.tx_type = 'PAY'

          UPDATE tr
          SET    ded_type_code = t1.tx_item,
                 ded_cost_code = t1.cost_code,
                 tr.Current_deduction_amount = t1.Current_deduction_amount,
				 tr.Ytd_deduction_amount=t1.Ytd_deduction_amount
          FROM   #tmpctab tr
          INNER JOIN #tmptxagg T1
          ON tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
          WHERE t1.tx_type = 'DED';

          --  final resultset
          SELECT #tmpctab.pay_sheet_id AS idpay_sheet,
                 #tmpctab.pay_type_code,
                 #tmpctab.pay_work_state,
                 #tmpctab.pay_cost_code,
                 #tmpctab.pay_units,
                 #tmpctab.hour_units,
                 #tmpctab.pay_rate,
				 #tmpctab.Current_deduction_amount,
                 #tmpctab.Ytd_deduction_amount,
                 #tmpctab.pay_taxable_gross,
                 #tmpctab.pay_nontaxable_gross,
                 #tmpctab.pay_taxable_units,
                 #tmpctab.pay_nontaxable_units,
                 #tmpctab.hour_taxable_units,
                 #tmpctab.hour_nontaxable_units,
                 #tmpctab.ded_type_code,
                 #tmpctab.ded_cost_code,
                 #tmpctab.ded_amount
          FROM   #tmpctab
          ORDER  BY
            #tmpctab.rownum
			
      END Try
=======
        UPDATE      tr
           SET      pay_type_code = t1.tx_item,
                    pay_work_state = t1.work_state,
                    pay_cost_code = t1.cost_code,
                    pay_units = t1.pay_units,
                    hour_units = t1.hour_units,
                    pay_rate = t1.tx_rate,
                    pay_amount = t1.Current_deduction_amount,
                    pay_taxable_gross = t1.pay_taxable_gross,
                    pay_nontaxable_gross = t1.pay_nontaxable_gross,
                    pay_taxable_units = t1.pay_taxable_units,
                    pay_nontaxable_units = t1.pay_nontaxable_units,
                    hour_taxable_units = t1.hour_taxable_units,
                    hour_nontaxable_units = t1.hour_nontaxable_units
          FROM      #tmpctab tr
         INNER JOIN #tmptxagg t1
            ON tr.pay_sheet_id = t1.pay_sheet_id
           AND tr.rownum       = t1.rownum
         WHERE      t1.tx_type = 'PAY';

        UPDATE      tr
           SET      ded_type_code = T1.tx_item,
                    ded_cost_code = T1.cost_code,
                    Curr_ded_amount = T1.Current_deduction_amount,
                    Ytd_ded_amount = T1.Ytd_deduction_amount
          FROM      #tmpctab tr
         INNER JOIN #tmptxagg T1
            ON tr.pay_sheet_id = T1.pay_sheet_id
           AND tr.rownum       = T1.rownum
         WHERE      T1.tx_type = 'DED';

        --  final resultset
        SELECT #tmpctab.pay_sheet_id AS idpay_sheet,
               #tmpctab.pay_type_code,
               #tmpctab.pay_work_state,
               #tmpctab.pay_cost_code,
               #tmpctab.pay_units,
               #tmpctab.hour_units,
               #tmpctab.pay_rate,
               #tmpctab.pay_amount,
               #tmpctab.pay_taxable_gross,
               #tmpctab.pay_nontaxable_gross,
               #tmpctab.pay_taxable_units,
               #tmpctab.pay_nontaxable_units,
               #tmpctab.hour_taxable_units,
               #tmpctab.hour_nontaxable_units,
               #tmpctab.ded_type_code,
               #tmpctab.ded_cost_code,
               #tmpctab.Curr_ded_amount,
               Ytd_ded_amount
          FROM #tmpctab
         ORDER BY #tmpctab.rownum;
		 
    END TRY
    BEGIN CATCH
        SELECT ERROR_LINE(),
               ERROR_MESSAGE();
    END CATCH;
>>>>>>> e228fe5fa2 (#17672 changed for YTD in adjustment)

--  temp tables and variables

<<<<<<< HEAD
      --  temp tables and variables
      
            DROP TABLE IF EXISTS #tmpkeys;
			DROP TABLE IF EXISTS Tmpkeys2;
			DROP TABLE IF EXISTS #tmptx;
			DROP TABLE IF EXISTS #tmptxagg;
			DROP TABLE IF EXISTS #tmptxagg2;
			DROP TABLE IF EXISTS #tmpctab;
			DROP TABLE IF EXISTS #tmp_client_id;
			DROP TABLE IF EXISTS #tmp_project_id;
			DROP TABLE IF EXISTS #tmp_gross_lines;
		
  END
>>>>>>> aa7d438af9 (#17672 created new jrxml and SP)
=======
DROP TABLE IF EXISTS #tmpkeys;
DROP TABLE IF EXISTS Tmpkeys2;
DROP TABLE IF EXISTS #tmptx;
DROP TABLE IF EXISTS #tmptxagg;
DROP TABLE IF EXISTS #tmptxagg2;
DROP TABLE IF EXISTS #tmpctab;
DROP TABLE IF EXISTS #tmp_client_id;
DROP TABLE IF EXISTS #tmp_project_id;
DROP TABLE IF EXISTS #tmp_gross_lines;

END;
>>>>>>> e228fe5fa2 (#17672 changed for YTD in adjustment)

GO


