USE [Caps_Pay_Payroll_Dev_Redesign]
GO

/****** Object:  StoredProcedure [CapsPay].[rp_check_register_summary_bmp]    Script Date: 2/4/2020 11:07:56 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER OFF
GO


ALTER PROCEDURE [CapsPay].[rp_check_register_summary_bmp] @P_Office                 TINYINT,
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
          IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
            DROP TABLE #tmpkeys

          IF OBJECT_ID('tempdb..tmpKeys2') IS NOT NULL
            DROP TABLE Tmpkeys2

          IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
            DROP TABLE #tmptx

          IF OBJECT_ID('tempdb..#tmpTxAgg') IS NOT NULL
            DROP TABLE #tmptxagg

          IF OBJECT_ID('tempdb..#tmpTxAgg2') IS NOT NULL
            DROP TABLE #tmptxagg2

          IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
            DROP TABLE #tmpctab

          IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id

          IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
            DROP TABLE #tmp_project_id

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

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
               pay_amount            DECIMAL(18, 2),
               pay_taxable_gross     DECIMAL(18, 2),
               pay_nontaxable_gross  DECIMAL(18, 2),
               pay_taxable_units     DECIMAL(18, 2),
               pay_nontaxable_units  DECIMAL(18, 2),
               hour_taxable_units    DECIMAL(18, 2),
               hour_nontaxable_units DECIMAL(18, 2),
               ded_type_code         VARCHAR(100),
               ded_cost_code         VARCHAR(100),
               ded_amount            DECIMAL(18, 2),
               fr_type_code          VARCHAR(100),
               fr_cost_code          VARCHAR(100),
               fr_amount             DECIMAL(18, 2),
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
               tx_amount              DECIMAL(18, 2),
               pay_taxable_gross      DECIMAL(18, 2),
               pay_nontaxable_gross   DECIMAL(18, 2),
               pay_taxable_units      DECIMAL(18, 2),
               pay_nontaxable_units   DECIMAL(18, 2),
               hour_taxable_units     DECIMAL(18, 2),
               hour_nontaxable_units  DECIMAL(18, 2),
               is_negative_adjustment TINYINT,
               PRIMARY KEY(table_id)
            )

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

          CREATE TABLE #tmp_client_prod_job_num_id
            (
               client_prod_job_num_id BIGINT
            )

          SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
                   + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          --  Grab the keys
          INSERT INTO #tmpkeys
                      (pay_sheet_id)
          SELECT     ps.pay_sheet_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                            AND pb.is_deleted = 0
          --  capture all invoices/batches when a single invoice number/batch is supplied            
          INNER JOIN Capspay.Pr_Invoice inv2 ON ig.invoice_group_id = inv2.invoice_group_id
                                                AND inv2.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb2 ON inv2.invoice_id = pb2.invoice_id
                                             AND pb2.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
                                                 AND office.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          WHERE      ig.eor_id = @P_Eor_Id
                     AND (@P_Invoice_Group_Id_From IS NULL
                           OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                     AND (@P_Invoice_Num_From IS NULL
                           OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                     AND (@P_Batch_From IS NULL
                           OR (pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To))
                     AND (@P_Ssn_From IS NULL
                           OR (emp_m.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                     AND (@P_Office IS NULL
                           OR (office.office_id = @P_Office))
                     AND (@P_Client_Id IS NULL
                           OR (Cl.client_id IN (SELECT *
                                                FROM   #tmp_client_id)))
                     AND (@P_Project_Id IS NULL
                           OR (Proj.project_id IN (SELECT *
                                                   FROM   #tmp_project_id)))
                     AND (@P_Client_Prod_Job_Num_Id IS NULL
                           OR (proj.Job_Number IN (SELECT *
                                                               FROM   #tmp_client_prod_job_num_id)))
                     AND (@P_Invoice_Date_From IS NULL
                           OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                     AND (@P_Work_Date_From IS NULL
                           OR (tch.start_of_week BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
                     AND (ig.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Num_From IS NOT NULL
                                    AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                OR (@P_Batch_From IS NOT NULL
                                    AND @P_Batch_From = @P_Batch_To)))
                     AND ig.is_deleted = 0
          GROUP      BY
            ps.pay_sheet_id

          SELECT *
          INTO   #tmp_gross_lines
          FROM   (
                 --Gross
                 SELECT          tcg.work_state,
                                 tch.timecard_header_id,
                                 tcg.pay_type_id,
                                 COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                 COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                 COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                 COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                 COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                 tcg.g_calc_pay_rate AS calc_rate,
                                 tcg.g_hours AS pay_units,
                                 tcg.g_gross AS pay_amount,
                                 tcg.is_taxable
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                AND tcd.is_deleted = 0
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                  AND tcg.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
                 INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                 WHERE           tch.is_deleted = 0
                 UNION ALL
                 --Hour card expenses with no timecard day
                 SELECT          tcg.work_state,
                                 tch.timecard_header_id,
                                 tcg.pay_type_id,
                                 COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                 COALESCE(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                 COALESCE(tcg.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                 COALESCE(tcg.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                 COALESCE(tcg.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                 tcg.g_calc_pay_rate AS calc_rate,
                                 tcg.g_hours AS pay_units,
                                 tcg.g_gross AS pay_amount,
                                 tcg.is_taxable
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
                 INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                 WHERE           tch.is_deleted = 0
                                 AND tcg.timecard_day_id IS NULL
                 --Expenses
                 UNION ALL
                 SELECT          loc.loc_state AS work_state,
                                 tch.timecard_header_id,
                                 tce.pay_type_id,
                                 COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                 COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                 COALESCE(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                 COALESCE(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                 COALESCE(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                 tce.expense_rate AS calc_rate,
                                 tce.expense_quantity AS pay_units,
                                 tce.expense_amount AS pay_amount,
                                 tce.is_taxable
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                           AND tce.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
                 INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                 WHERE           tch.is_deleted = 0
                                 AND isnull(tch.timecard_type_id, 0) != 5
                  --Other Pay
                  UNION ALL
                  SELECT          loc.loc_state AS work_state,
                                  tch.timecard_header_id,
                                  tco.pay_type_id,
                                  COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                  COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                  COALESCE(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                  COALESCE(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                  COALESCE(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                  tco.other_pay_rate AS calc_rate,
                                  tco.other_pay_quantity AS pay_units,
                                  tco.other_pay_total_gross AS pay_amount,
                                  is_taxable AS is_taxable
                  FROM            Capspay.Tc_Timecard_Header tch
                  INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                              AND tco.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                          AND proj_loc.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                             AND loc.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                          AND tch_tk.is_deleted = 0
                  INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                  WHERE           tch.is_deleted = 0
                                  AND isnull(tch.timecard_type_id, 0) != 5) AS a

          --  Transactions
          --  Earnings - gross pay
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       work_state,
                       pay_units,
                       hour_units,
                       tx_rate,
                       sort_order,
                       cost_code,
                       tx_amount,
                       pay_taxable_gross,
                       pay_nontaxable_gross,
                       pay_taxable_units,
                       pay_nontaxable_units,
                       hour_taxable_units,
                       hour_nontaxable_units,
                       is_negative_adjustment)
          SELECT          0,
                          'PAY' AS tx_type,
                          pt.description AS tx_item,
                          tcg.work_state,
                          SUM(CASE
                                WHEN pt.is_show_hours = 0 THEN
                                  isnull(tcg.pay_units, 0)
                                ELSE
                                  0
                              END) AS pay_units,
                          SUM(CASE
                                WHEN pt.is_show_hours = 1 THEN
                                  isnull(tcg.pay_units, 0)
                                ELSE
                                  0
                              END) AS hour_units,
                          tcg.calc_rate AS tx_rate,
                          pt.sort_order AS sort_order,
                          concat(isnull((tcg.tk1_val), ''), CASE
                                                              WHEN isnull((tcg.tk2_val), '') > '' THEN
                                                                concat('.', tcg.tk2_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((tcg.tk3_val), '') > '' THEN
                                                                     concat('.', tcg.tk3_val)
                                                                   ELSE
                                                                     ''
                                                                 END, CASE
                                                                        WHEN isnull((tcg.tk4_val), '') > '' THEN
                                                                          concat('.', tcg.tk4_val)
                                                                        ELSE
                                                                          ''
                                                                      END, CASE
                                                                             WHEN isnull((tcg.tk5_val), '') > '' THEN
                                                                               concat('.', tcg.tk5_val)
                                                                             ELSE
                                                                               ''
                                                                           END) AS cost_code,
                          SUM(tcg.pay_amount) AS tx_amount,
                          SUM(CASE
                                WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                                  tcg.pay_amount
                                ELSE
                                  0
                              END) AS pay_taxable_gross,
                          SUM(CASE
                                WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                                  tcg.pay_amount
                                ELSE
                                  0
                              END) AS pay_nontaxable_gross,
                          SUM(CASE
                                WHEN pt.is_show_hours = 0 THEN
                                  CASE
                                    WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                                      tcg.pay_units
                                    ELSE
                                      0
                                  END
                                ELSE
                                  0
                              END) AS pay_taxable_units,
                          SUM(CASE
                                WHEN pt.is_show_hours = 0 THEN
                                  CASE
                                    WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                                      tcg.pay_units
                                    ELSE
                                      0
                                  END
                                ELSE
                                  0
                              END) AS pay_nontaxable_units,
                          SUM(CASE
                                WHEN pt.is_show_hours = 1 THEN
                                  CASE
                                    WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                                      tcg.pay_units
                                    ELSE
                                      0
                                  END
                                ELSE
                                  0
                              END) AS hour_taxable_units,
                          SUM(CASE
                                WHEN pt.is_show_hours = 1 THEN
                                  CASE
                                    WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                                      tcg.pay_units
                                    ELSE
                                      0
                                  END
                                ELSE
                                  0
                              END) AS hour_nontaxable_units,
                          tcha.is_negative_adjustment
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          LEFT JOIN       Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
          GROUP           BY
            tcg.work_state,
            pt.sort_order,
            pt.description,
            tcg.work_state,
            tcg.calc_rate,
            concat(isnull((tcg.tk1_val), ''), CASE
                                                WHEN isnull((tcg.tk2_val), '') > '' THEN
                                                  concat('.', tcg.tk2_val)
                                                ELSE
                                                  ''
                                              END, CASE
                                                     WHEN isnull((tcg.tk3_val), '') > '' THEN
                                                       concat('.', tcg.tk3_val)
                                                     ELSE
                                                       ''
                                                   END, CASE
                                                          WHEN isnull((tcg.tk4_val), '') > '' THEN
                                                            concat('.', tcg.tk4_val)
                                                          ELSE
                                                            ''
                                                        END, CASE
                                                               WHEN isnull((tcg.tk5_val), '') > '' THEN
                                                                 concat('.', tcg.tk5_val)
                                                               ELSE
                                                                 ''
                                                             END),
            tcha.is_negative_adjustment
          ORDER           BY
            pt.sort_order,
            pt.description,
            tcg.work_state,
            tcg.calc_rate,
            tcha.is_negative_adjustment

          --  Deductions - employee tax
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       tx_amount,
                       is_negative_adjustment)
          SELECT          0,
                          'DED',
                          CASE
                            WHEN isnull((emp_tax.state), '') != '' THEN
                              concat(taxType.description, ' - ', emp_tax.state)
                            ELSE
                              taxType.description
                          END AS tx_item,
                          taxType.sort_order AS sort_order,
                          SUM(isnull(emp_tax.amount, 0)),
                          tcha.is_negative_adjustment AS is_negative_adjustment
          FROM            #tmpkeys
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeys.pay_sheet_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Eor_Tax emp_tax ON emp_tax.timecard_header_id = tch.timecard_header_id
                                                        AND emp_tax.is_employee_tax = 1
                                                        AND emp_tax.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_Type taxType ON emp_tax.tax_type_id = taxType.tax_type_id
                                                         AND taxType.is_deleted = 0
          GROUP           BY
            CASE
              WHEN isnull((emp_tax.state), '') != '' THEN
                concat(taxType.description, ' - ', emp_tax.state)
              ELSE
                taxType.description
            END,
            taxType.sort_order,
            tcha.is_negative_adjustment
          ORDER           BY
            taxType.sort_order,
            tx_item

          --  Deductions - regular
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       tx_amount,
                       is_negative_adjustment)
          SELECT          0,
                          'DED',
                          ded_type.description,
                          10000,
                          SUM(isnull(ded.amount, 0)),
                          tcha.is_negative_adjustment AS is_negative_adjustment
          FROM            #tmpkeys
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Deduction ded ON tch.timecard_header_id = ded.timecard_header_id
                                                               AND ded.is_deleted = 0
                                                               AND ded.is_not_taken = 0
          INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = ded_type.deduction_type_id
          GROUP           BY
            ded_type.description,
            tcha.is_negative_adjustment
          ORDER           BY
            ded_type.description

          --  Deductions - garnishments
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       tx_amount,
                       is_negative_adjustment)
          SELECT     0,
                     'DED' AS tx_type,
                     garn_type.garnishment_type,
                     100000 AS sort_order,
                     SUM(isnull(garn.amount, 0)) AS tx_amount,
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

          --  Deductions - trusts
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       tx_amount,
                       is_negative_adjustment)
          SELECT     0,
                     'DED' AS tx_type,
                     COALESCE(vendor.vendor_name, 'Trust Fund'),
                     400000 AS sort_order,
                     SUM(isnull(trust.amount, 0)) AS tx_amount,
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

          --  Employer fringes
          --  Non-wage compensation
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       cost_code,
                       tx_amount,
                       is_negative_adjustment)
          SELECT     0,
                     'FR',
                     CASE
                       WHEN isnull((billing.work_state), '') != '' THEN
                         concat(dedType.description, ' - ', billing.work_state)
                       ELSE
                         dedType.description
                     END AS tx_item,
                     1 AS sort_order,
                     concat(isnull((billing.tk1_val), ''), CASE
                                                             WHEN isnull((billing.tk2_val), '') > '' THEN
                                                               concat('.', billing.tk2_val)
                                                             ELSE
                                                               ''
                                                           END, CASE
                                                                  WHEN isnull((billing.tk3_val), '') > '' THEN
                                                                    concat('.', billing.tk3_val)
                                                                  ELSE
                                                                    ''
                                                                END, CASE
                                                                       WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                         concat('.', billing.tk4_val)
                                                                       ELSE
                                                                         ''
                                                                     END, CASE
                                                                            WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                              concat('.', billing.tk5_val)
                                                                            ELSE
                                                                              ''
                                                                          END) AS cost_code,
                     SUM(isnull(billing.amount, 0)),
                     tcha.is_negative_adjustment
          FROM       #tmpkeys
          INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tch.timecard_header_id = billing.timecard_header_id
                                                                      AND billing.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
          WHERE      dedType.is_billable_deduction = 0
          GROUP      BY
            CASE
              WHEN isnull((billing.work_state), '') != '' THEN
                concat(dedType.description, ' - ', billing.work_state)
              ELSE
                dedType.description
            END,
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment
          ORDER      BY
            CASE
              WHEN isnull((billing.work_state), '') != '' THEN
                concat(dedType.description, ' - ', billing.work_state)
              ELSE
                dedType.description
            END,
            tcha.is_negative_adjustment;

          --  Union Fringes
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       cost_code,
                       tx_amount,
                       is_negative_adjustment)
          SELECT     0,
                     'FR',
                     isnull((frType.fringe_sub_type), ''),
                     MAX(frType.print_order) AS print_order,
                     concat(isnull((billing.tk1_val), ''), CASE
                                                             WHEN isnull((billing.tk2_val), '') > '' THEN
                                                               concat('.', billing.tk2_val)
                                                             ELSE
                                                               ''
                                                           END, CASE
                                                                  WHEN isnull((billing.tk3_val), '') > '' THEN
                                                                    concat('.', billing.tk3_val)
                                                                  ELSE
                                                                    ''
                                                                END, CASE
                                                                       WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                         concat('.', billing.tk4_val)
                                                                       ELSE
                                                                         ''
                                                                     END, CASE
                                                                            WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                              concat('.', billing.tk5_val)
                                                                            ELSE
                                                                              ''
                                                                          END) AS cost_code,
                     SUM(isnull(billing.fringe_amount, 0)),
                     tcha.is_negative_adjustment
          FROM       #tmpkeys
          INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                                  AND billing.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                      AND frLine.is_bill_to_client = 1
          INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
          WHERE      frType.is_holiday = 0
                     AND frType.is_vacation = 0
          GROUP      BY
            isnull((frType.fringe_sub_type), ''),
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment
          ORDER      BY
            isnull((frType.fringe_sub_type), ''),
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment

          --  Taxes
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       cost_code,
                       tx_amount,
                       is_negative_adjustment)
          SELECT          0,
                          'FR',
                          CASE
                            WHEN isnull((billing.work_state), '') != '' THEN
                              concat(taxType.description, ' - ', billing.work_state)
                            ELSE
                              taxType.description
                          END AS tx_item,
                          taxType.sort_order,
                          concat(isnull((billing.tk1_val), ''), CASE
                                                                  WHEN isnull((billing.tk2_val), '') > '' THEN
                                                                    concat('.', billing.tk2_val)
                                                                  ELSE
                                                                    ''
                                                                END, CASE
                                                                       WHEN isnull((billing.tk3_val), '') > '' THEN
                                                                         concat('.', billing.tk3_val)
                                                                       ELSE
                                                                         ''
                                                                     END, CASE
                                                                            WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                              concat('.', billing.tk4_val)
                                                                            ELSE
                                                                              ''
                                                                          END, CASE
                                                                                 WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                                   concat('.', billing.tk5_val)
                                                                                 ELSE
                                                                                   ''
                                                                               END) AS cost_code,
                          SUM(isnull(billing.amount, 0)),
                          tcha.is_negative_adjustment
          FROM            #tmpkeys
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Billing_Tax billing ON tch.timecard_header_id = billing.timecard_header_id
                                                                     AND billing.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                         AND taxType.is_employer = 1
          GROUP           BY
            taxType.sort_order,
            CASE
              WHEN isnull((billing.work_state), '') != '' THEN
                concat(taxType.description, ' - ', billing.work_state)
              ELSE
                taxType.description
            END,
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment
          ORDER           BY
            taxType.sort_order,
            CASE
              WHEN isnull((billing.work_state), '') != '' THEN
                concat(taxType.description, ' - ', billing.work_state)
              ELSE
                taxType.description
            END,
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment;

          --  W/C & Fees
          INSERT INTO #tmptx
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       sort_order,
                       cost_code,
                       tx_amount,
                       is_negative_adjustment)
          SELECT          0,
                          'FR',
                          CASE
                            WHEN isnull((billing.work_state), '') != '' THEN
                              concat(billing.description, ' - ', billing.work_state)
                            ELSE
                              billing.description
                          END AS tx_item,
                          99999,
                          concat(isnull((billing.tk1_val), ''), CASE
                                                                  WHEN isnull((billing.tk2_val), '') > '' THEN
                                                                    concat('.', billing.tk2_val)
                                                                  ELSE
                                                                    ''
                                                                END, CASE
                                                                       WHEN isnull((billing.tk3_val), '') > '' THEN
                                                                         concat('.', billing.tk3_val)
                                                                       ELSE
                                                                         ''
                                                                     END, CASE
                                                                            WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                              concat('.', billing.tk4_val)
                                                                            ELSE
                                                                              ''
                                                                          END, CASE
                                                                                 WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                                   concat('.', billing.tk5_val)
                                                                                 ELSE
                                                                                   ''
                                                                               END) AS cost_code,
                          SUM(isnull(billing.amount, 0)),
                          tcha.is_negative_adjustment
          FROM            #tmpkeys
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON #tmpkeys.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Vw_Timecard_Billing billing ON tch.timecard_header_id = billing.timecard_header_id
                                                                 AND billing.is_deleted = 0
          WHERE           isnull(billing.line_type, '') NOT IN ('D', 'T')
          GROUP           BY
            CASE
              WHEN isnull((billing.work_state), '') != '' THEN
                concat(billing.description, ' - ', billing.work_state)
              ELSE
                billing.description
            END,
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment
          ORDER           BY
            CASE
              WHEN isnull((billing.work_state), '') != '' THEN
                concat(billing.description, ' - ', billing.work_state)
              ELSE
                billing.description
            END,
            concat(isnull((billing.tk1_val), ''), CASE
                                                    WHEN isnull((billing.tk2_val), '') > '' THEN
                                                      concat('.', billing.tk2_val)
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN isnull((billing.tk3_val), '') > '' THEN
                                                           concat('.', billing.tk3_val)
                                                         ELSE
                                                           ''
                                                       END, CASE
                                                              WHEN isnull((billing.tk4_val), '') > '' THEN
                                                                concat('.', billing.tk4_val)
                                                              ELSE
                                                                ''
                                                            END, CASE
                                                                   WHEN isnull((billing.tk5_val), '') > '' THEN
                                                                     concat('.', billing.tk5_val)
                                                                   ELSE
                                                                     ''
                                                                 END),
            tcha.is_negative_adjustment;

          --  aggregate results before cross-Tab
          --  remove rows with 0 amount
          DELETE FROM #tmptx
          WHERE  tx_amount = 0

          SELECT TOP 0 *
          INTO   #tmptxagg
          FROM   #tmptx

          INSERT INTO #tmptxagg
                      (pay_sheet_id,
                       tx_type,
                       tx_item,
                       pay_units,
                       hour_units,
                       sort_order,
                       tx_amount,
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
                 SUM(tx_amount) AS tx_amount,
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

          SET IDENTITY_INSERT #tmptxagg2 ON

          INSERT INTO #tmptxagg2
                      (table_id,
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
                       tx_amount,
                       pay_taxable_gross,
                       pay_nontaxable_gross,
                       pay_taxable_units,
                       pay_nontaxable_units,
                       hour_taxable_units,
                       hour_nontaxable_units)
          SELECT table_id,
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
                 tx_amount,
                 pay_taxable_gross,
                 pay_nontaxable_gross,
                 pay_taxable_units,
                 pay_nontaxable_units,
                 hour_taxable_units,
                 hour_nontaxable_units
          FROM   #tmptxagg

          SET IDENTITY_INSERT #tmptxagg2 OFF

          --  now we can create a sequence number within the pay sheet
          UPDATE #tmptxagg
          SET    rownum = tmp2.rno
          FROM   #tmptxagg
                 INNER JOIN (SELECT table_id AS id,
                                    row_number()
                                      OVER(
                                        Partition BY pay_sheet_id, tx_type
                                        ORDER BY table_id) AS rno
                             FROM   #tmptxagg2) tmp2 ON table_id = tmp2.id

          UPDATE #tmptxagg2
          SET    rownum = tmp2.rno
          FROM   #tmptxagg2
                 INNER JOIN (SELECT table_id AS id,
                                    row_number()
                                      OVER(
                                        Partition BY pay_sheet_id, tx_type
                                        ORDER BY table_id) AS rno
                             FROM   #tmptxagg) tmp2 ON table_id = tmp2.id

          --  create cross-tab result set (Pay and Ded items side-by-side)
          INSERT #tmpctab
                 (pay_sheet_id,
                  rownum)
          SELECT    t1.pay_sheet_id,
                    COALESCE(t1.rownum, t2.rownum) AS sequence
          FROM      #tmptxagg t1
          LEFT JOIN #tmptxagg2 t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                     AND t1.rownum = t2.rownum
          GROUP     BY
            t1.pay_sheet_id,
            COALESCE(t1.rownum, t2.rownum)
/*  OLD CODE
          UPDATE #tmpctab
          SET    pay_type_code = t1.tx_item,
                 pay_work_state = t1.work_state,
                 pay_cost_code = t1.cost_code,
                 pay_units = t1.pay_units,
                 hour_units = t1.hour_units,
                 pay_rate = t1.tx_rate,
                 pay_amount = t1.tx_amount,
                 pay_taxable_gross = t1.pay_taxable_gross,
                 pay_nontaxable_gross = t1.pay_nontaxable_gross,
                 pay_taxable_units = t1.pay_taxable_units,
                 pay_nontaxable_units = t1.pay_nontaxable_units,
                 hour_taxable_units = t1.hour_taxable_units,
                 hour_nontaxable_units = t1.hour_nontaxable_units
          FROM   #tmpctab tr,
                 #tmptxagg t1
          WHERE  tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
                 AND t1.tx_type = 'PAY'

          UPDATE #tmpctab
          SET    ded_type_code = t1.tx_item,
                 ded_cost_code = t1.cost_code,
                 ded_amount = t1.tx_amount
          FROM   #tmpctab tr,
                 #tmptxagg T1
          WHERE  tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
                 AND t1.tx_type = 'DED';

          UPDATE #tmpctab
          SET    fr_type_code = t1.tx_item,
                 fr_cost_code = t1.cost_code,
                 fr_amount = t1.tx_amount
          FROM   #tmpctab tr,
                 #tmptxagg t1
          WHERE  tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
                 AND t1.tx_type = 'FR';
*/

          UPDATE tr
          SET    pay_type_code = t1.tx_item,
                 pay_work_state = t1.work_state,
                 pay_cost_code = t1.cost_code,
                 pay_units = t1.pay_units,
                 hour_units = t1.hour_units,
                 pay_rate = t1.tx_rate,
                 pay_amount = t1.tx_amount,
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
                 ded_amount = t1.tx_amount
          FROM   #tmpctab tr
          INNER JOIN #tmptxagg T1
          ON tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
          WHERE t1.tx_type = 'DED';

          UPDATE tr
          SET    fr_type_code = t1.tx_item,
                 fr_cost_code = t1.cost_code,
                 fr_amount = t1.tx_amount
          FROM   #tmpctab tr
          INNER JOIN  #tmptxagg t1
          ON  tr.pay_sheet_id = t1.pay_sheet_id
                 AND tr.rownum = t1.rownum
          WHERE t1.tx_type = 'FR';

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
                 #tmpctab.ded_amount,
                 #tmpctab.fr_type_code,
                 #tmpctab.fr_cost_code,
                 #tmpctab.fr_amount
          FROM   #tmpctab
          ORDER  BY
            #tmpctab.rownum
      END Try

      BEGIN Catch
          SELECT error_line(),
                 error_message()
      END Catch

      --  temp tables and variables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..tmpKeys2') IS NOT NULL
        DROP TABLE Tmpkeys2

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpTxAgg') IS NOT NULL
        DROP TABLE #tmptxagg

      IF OBJECT_ID('tempdb..#tmpTxAgg2') IS NOT NULL
        DROP TABLE #tmptxagg2

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines
  END

GO


