DROP PROCEDURE CapsPay.usp_batch_inquiry_list

GO

CREATE PROCEDURE CapsPay.usp_batch_inquiry_list (@p_office_id           TINYINT,
                                                 @p_invoice_num         BIGINT,
                                                 @p_batch_id            BIGINT,
                                                 @p_client_id           INT,
                                                 @p_project_id          INT,
                                                 @p_batch_status        VARCHAR(15),
                                                 @p_all_invoices        BIT,
                                                 @p_inv_pay_date_from   DATE,
                                                 @p_inv_pay_date_to     DATE,
                                                 @p_all_created_batches BIT,
                                                 @p_batch_created_from  DATE,
                                                 @p_batch_created_to    DATE,
                                                 @p_all_due_batches     BIT,
                                                 @p_batch_due_from      DATE,
                                                 @p_batch_due_to        DATE,
                                                 @p_batch_totals        BIT,
                                                 @p_pageOffset          SMALLINT,
                                                 @p_pageLimit           SMALLINT)
AS
    SET NOCOUNT ON;
    SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      /*Usage: Batch Enquiry Screen in the Main App*/
      BEGIN TRY
          --Create Temp tables
          IF OBJECT_ID('tempdb..#tmp_tc_List') IS NOT NULL
            DROP TABLE #tmp_tc_List

          IF OBJECT_ID('tempdb..#tmp_batch_fl_date') IS NOT NULL
            DROP TABLE #tmp_batch_fl_date

          IF OBJECT_ID('tempdb..#tmp_batch_gross') IS NOT NULL
            DROP TABLE #tmp_batch_gross

          IF OBJECT_ID('tempdb..#tmp_batch_expenses') IS NOT NULL
            DROP TABLE #tmp_batch_expenses

          IF OBJECT_ID('tempdb..#tmp_batch_other_pay') IS NOT NULL
            DROP TABLE #tmp_batch_other_pay

          IF OBJECT_ID('tempdb..#tmp_batch_bill') IS NOT NULL
            DROP TABLE #tmp_batch_bill

          IF OBJECT_ID('tempdb..#tmp_batch_fringe') IS NOT NULL
            DROP TABLE #tmp_batch_fringe

          CREATE TABLE #tmp_tc_List
            (
               batch_id           BIGINT,
               timecard_header_id BIGINT
            )

          --Filtered Batches
          IF(@p_PageOffset IS NULL
             AND @p_PageLimit IS NULL)
            BEGIN
                INSERT INTO #tmp_tc_List
                SELECT          DISTINCT
                                pb.batch_id AS batch_id,
                                tch.timecard_header_id AS timecard_header_id
                FROM            CapsPay.pa_batch pb
                INNER JOIN      CapsPay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                INNER JOIN      CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      CapsPay.cl_client cl ON cl.client_id = proj.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                          AND inv.is_deleted = 0
                LEFT OUTER JOIN CapsPay.pr_invoice_group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                               AND ig.is_deleted = 0
                WHERE           pb.is_deleted = 0
                                AND (@p_office_id IS NULL
                                      OR ig.office_id = @p_office_id)
                                AND (@p_invoice_num IS NULL
                                      OR inv.invoice_num = @p_invoice_num)
                                AND (@p_batch_id IS NULL
                                      OR pb.batch_id = @p_batch_id)
                                AND (@p_client_id IS NULL
                                      OR cl.client_id = @p_client_id)
                                AND (@p_project_id IS NULL
                                      OR proj.project_id = @p_project_id)
                                AND (@p_batch_status IS NULL
                                      OR iif(@p_batch_status = 'Open', iif(@p_batch_status IN ('open', 'pre-invoiced', 'approved'), 1, 0), iif(@p_batch_status IN ('invoiced', 'sent'), 1, 0)) = 1)
                                AND (@p_all_invoices = 1
                                      OR (ig.pay_date BETWEEN @p_inv_pay_date_from AND @p_inv_pay_date_to))
                                AND (@p_all_created_batches = 1
                                      OR (pb.created_on BETWEEN @p_batch_created_from AND @p_batch_created_to))
                                AND (@p_all_due_batches = 1
                                      OR (pb.due_date BETWEEN @p_batch_due_from AND @p_batch_due_to))

                SELECT COUNT(*) AS total_rows
                FROM   #tmp_tc_List
            END
          ELSE
            BEGIN
                INSERT INTO #tmp_tc_List
                SELECT          DISTINCT
                                pb.batch_id AS batch_id,
                                tch.timecard_header_id AS timecard_header_id
                FROM            CapsPay.pa_batch pb
                INNER JOIN      CapsPay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                INNER JOIN      CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      CapsPay.cl_client cl ON cl.client_id = proj.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                          AND inv.is_deleted = 0
                LEFT OUTER JOIN CapsPay.pr_invoice_group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                               AND ig.is_deleted = 0
                WHERE           pb.is_deleted = 0
                                AND (@p_office_id IS NULL
                                      OR ig.office_id = @p_office_id)
                                AND (@p_invoice_num IS NULL
                                      OR inv.invoice_num = @p_invoice_num)
                                AND (@p_batch_id IS NULL
                                      OR pb.batch_id = @p_batch_id)
                                AND (@p_client_id IS NULL
                                      OR cl.client_id = @p_client_id)
                                AND (@p_project_id IS NULL
                                      OR proj.project_id = @p_project_id)
                                AND (@p_batch_status IS NULL
                                      OR iif(@p_batch_status = 'Open', iif(@p_batch_status IN ('open', 'pre-invoiced', 'approved'), 1, 0), iif(@p_batch_status IN ('invoiced', 'sent'), 1, 0)) = 1)
                                AND (@p_all_invoices = 1
                                      OR (ig.pay_date BETWEEN @p_inv_pay_date_from AND @p_inv_pay_date_to))
                                AND (@p_all_created_batches = 1
                                      OR (pb.created_on BETWEEN @p_batch_created_from AND @p_batch_created_to))
                                AND (@p_all_due_batches = 1
                                      OR (pb.due_date BETWEEN @p_batch_due_from AND @p_batch_due_to))
                ORDER BY pb.Batch_Id,tch.Timecard_Header_Id DESC OFFSET @p_pageOffset ROWS FETCH NEXT @p_pageLimit ROWS ONLY

                CREATE INDEX IX_tmp_tc_List
                  ON #tmp_tc_List(batch_id, timecard_header_id);

                --First and Last Work Date By Batch
                SELECT     ttc.batch_id AS batch_id,
                           MIN(tcd.g_date) AS first_work_date,
                           MAX(tcd.g_date) AS last_work_date
                INTO       #tmp_batch_fl_date
                FROM       #tmp_tc_List ttc
                INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                             AND tch.is_deleted = 0
                INNER JOIN CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = ttc.timecard_header_id
                                                          AND tcd.is_deleted = 0
                GROUP      BY
                  ttc.batch_id

                --Gross Amount
                SELECT     ttc.batch_id AS batch_id,
                           SUM(tcg.g_gross) AS gross_amount,
                           SUM(iif((emp.Employee_Type_Id != 2
                                    AND tcg.is_taxable = 1), tcg.g_gross, 0)) AS taxable_gross,
                           SUM(iif((emp.Employee_Type_Id != 2
                                    AND tcg.is_taxable = 0), tcg.g_gross, 0)) AS nontaxable_gross,
                           SUM(iif((emp.Employee_Type_Id = 2), tcg.g_gross, 0)) AS corp_gross
                INTO       #tmp_batch_gross
                FROM       #tmp_tc_List ttc
                INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                             AND tch.is_deleted = 0
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = ttc.timecard_header_id
                                                            AND tcg.is_deleted = 0
			 INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id AND proj_emp.Is_Deleted=0
			 INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Employee_Id = proj_emp.Employee_Id AND cl_emp.Is_Deleted=0
			 INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id AND emp.Is_Deleted=0
                GROUP      BY
                  ttc.batch_id

                --Expense Amount
                SELECT     ttc.batch_id AS batch_id,
                           SUM(tce.expense_amount) AS expense_amount,
                           SUM(iif((ed.is_taxable = 1
                                    AND emp.Employee_Type_Id != 2), tce.expense_amount, 0)) AS expense_taxable,
                           SUM(iif((ed.is_taxable = 0
                                    AND emp.Employee_Type_Id != 2), tce.expense_amount, 0)) AS expense_non_taxable,
                           SUM(iif((emp.Employee_Type_Id = 2), tce.expense_amount, 0)) AS corp_expense
                INTO       #tmp_batch_expenses
                FROM       #tmp_tc_List ttc
                INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                             AND tch.is_deleted = 0
                INNER JOIN CapsPay.tc_expense tce ON tce.timecard_header_id = ttc.timecard_header_id
                                                     AND tce.is_deleted = 0
                INNER JOIN CapsPay.as_expense_definition ed ON ed.expense_definition_id = tce.expense_definition_id
                                                               AND ed.is_deleted = 0
			 INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id AND proj_emp.Is_Deleted=0
			 INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Employee_Id = proj_emp.Employee_Id AND cl_emp.Is_Deleted=0
			 INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id AND emp.Is_Deleted=0
                GROUP      BY
                  ttc.batch_id

                --Other Pay Amount
                SELECT     ttc.batch_id AS batch_id,
                           SUM(tco.other_pay_total_gross) AS other_pay_amount,
                           SUM(iif(emp.Employee_Type_Id != 2, tco.other_pay_total_gross, 0)) AS other_pay_non_corp,
                           SUM(iif((emp.Employee_Type_Id = 2), tco.other_pay_total_gross, 0)) AS other_pay_corp
                INTO       #tmp_batch_other_pay
                FROM       #tmp_tc_List ttc
                INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                             AND tch.is_deleted = 0
                INNER JOIN CapsPay.tc_other_pay tco ON tco.timecard_header_id = ttc.timecard_header_id
                                                       AND tco.is_deleted = 0
			 INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id AND proj_emp.Is_Deleted=0
			 INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Employee_Id = proj_emp.Employee_Id AND cl_emp.Is_Deleted=0
			 INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id AND emp.Is_Deleted=0
                GROUP      BY
                  ttc.batch_id

                --Bill Amount
                SELECT     ttc.batch_id AS batch_id,
                           SUM(tcb.amount) AS bill_amount
                INTO       #tmp_batch_bill
                FROM       #tmp_tc_List ttc
                INNER JOIN CapsPay.vw_timecard_billing tcb ON tcb.timecard_header_id = ttc.timecard_header_id
                                                              AND tcb.is_deleted = 0
                GROUP      BY
                  ttc.batch_id

                --Fringe Amount
                SELECT     ttc.batch_id AS batch_id,
                           SUM(tcf.fringe_amount) AS fringe_amount
                INTO       #tmp_batch_fringe
                FROM       #tmp_tc_List ttc
                INNER JOIN CapsPay.tc_fringe tcf ON tcf.timecard_header_id = ttc.timecard_header_id
                                                    AND tcf.is_deleted = 0
                INNER JOIN CapsPay.fr_fringe_line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                         AND frl.is_bill_to_client = 1
                                                         AND frl.is_deleted = 0
                GROUP      BY
                  ttc.batch_id

                IF(@p_batch_totals = 1)
                  BEGIN
                      SELECT          DISTINCT
                                      bg.gross_amount + be.expense_amount
                                      + bo.other_pay_amount AS Total_payrolled,
                                      bg.gross_amount + be.expense_amount
                                      + bo.other_pay_amount + bb.bill_amount
                                      + bf.fringe_amount AS Total_Invoiced
                      FROM            #tmp_tc_List ttc
                      LEFT OUTER JOIN #tmp_batch_gross bg ON bg.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_expenses be ON be.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_other_pay bo ON bo.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_bill bb ON bb.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_fringe bf ON bf.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_fl_date bfl ON bfl.batch_id = ttc.batch_id
                  END
                ELSE
                  BEGIN
                      --Result
                      SELECT          DISTINCT
                                      proj.proj_name AS project_name,
                                      pb.batch_id AS batch_id,
                                      pb.batch_status AS batch_status,
                                      format(pb.created_on, 'yyyy-MM-dd') AS batch_created_date,
                                      format(ig.pay_date, 'yyyy-MM-dd') AS invoice_date,
                                      format(pb.due_date, 'yyyy-MM-dd') AS batch_due_date,
                                      cl.am_customer_num AS customer_number,
                                      inv.invoice_num AS invoice_number,
                                      bg.gross_amount + be.expense_amount
                                      + bo.other_pay_amount AS pr_total,
                                      bg.gross_amount + be.expense_amount
                                      + bo.other_pay_amount + bb.bill_amount
                                      + bf.fringe_amount AS invoice_total,
                                      cl.client_name AS client_name,
                                      cont_type.contract_type AS job_product,
                                      bg.taxable_gross + be.expense_taxable
                                      + bo.other_pay_non_corp AS taxable_wages,
                                      bg.nontaxable_gross
                                      + be.expense_non_taxable AS nontaxable_wages,
                                      bg.corp_gross + be.corp_expense
                                      + bo.other_pay_corp AS corp_wages,
                                      bfl.first_work_date AS first_work_date,
                                      bfl.last_work_date AS last_work_date
                      FROM            #tmp_tc_List ttc
                      INNER JOIN      CapsPay.pa_batch pb ON pb.batch_id = ttc.batch_id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      CapsPay.cl_client cl ON cl.client_id = proj.client_id
                                                              AND cl.is_deleted = 0
                      LEFT OUTER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                                AND inv.is_deleted = 0
                      LEFT OUTER JOIN CapsPay.pr_invoice_group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                     AND ig.is_deleted = 0
                      LEFT OUTER JOIN #tmp_batch_gross bg ON bg.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_expenses be ON be.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_other_pay bo ON bo.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_bill bb ON bb.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_fringe bf ON bf.batch_id = ttc.batch_id
                      LEFT OUTER JOIN #tmp_batch_fl_date bfl ON bfl.batch_id = ttc.batch_id
				  LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                  END
            END

          --Drop temp tables
          IF OBJECT_ID('tempdb..#tmp_tc_List') IS NOT NULL
            DROP TABLE #tmp_tc_List

          IF OBJECT_ID('tempdb..#tmp_batch_fl_date') IS NOT NULL
            DROP TABLE #tmp_batch_fl_date

          IF OBJECT_ID('tempdb..#tmp_batch_gross') IS NOT NULL
            DROP TABLE #tmp_batch_gross

          IF OBJECT_ID('tempdb..#tmp_batch_expenses') IS NOT NULL
            DROP TABLE #tmp_batch_expenses

          IF OBJECT_ID('tempdb..#tmp_batch_other_pay') IS NOT NULL
            DROP TABLE #tmp_batch_other_pay

          IF OBJECT_ID('tempdb..#tmp_batch_bill') IS NOT NULL
            DROP TABLE #tmp_batch_bill

          IF OBJECT_ID('tempdb..#tmp_batch_fringe') IS NOT NULL
            DROP TABLE #tmp_batch_fringe
      -----------------------------------------------------
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
