DROP PROCEDURE CapsPay.usp_batch_inquiry_list

GO

CREATE PROCEDURE [CapsPay].[usp_batch_inquiry_list] (@p_office_id           TINYINT,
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
									    @p_order_by		  VARCHAR(100),
                                                 @p_pageOffset          SMALLINT,
                                                 @p_pageLimit           SMALLINT)
AS
    SET NOCOUNT ON;
    SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      /*Usage: Batch Enquiry Screen in the Main App*/
      BEGIN TRY
          DECLARE @offset_rec_count INT
		DECLARE @sql NVARCHAR(4000)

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

          IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
            DROP TABLE #tmp_result

          CREATE TABLE #tmp_tc_List
            (
               batch_id           BIGINT,
               timecard_header_id BIGINT
            )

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
                                OR iif(@p_batch_status = 'Open', iif(pb.batch_status IN ('open', 'pre-invoiced', 'approved'), 1, 0), iif(pb.batch_status IN ('invoiced', 'sent'), 1, 0)) = 1)
                          AND (@p_all_invoices = 1
                                OR (ig.pay_date BETWEEN @p_inv_pay_date_from AND @p_inv_pay_date_to))
                          AND (@p_all_created_batches = 1
                                OR (pb.created_on BETWEEN @p_batch_created_from AND @p_batch_created_to))
                          AND (@p_all_due_batches = 1
                                OR (pb.due_date BETWEEN @p_batch_due_from AND @p_batch_due_to))

          CREATE INDEX IX_tmp_tc_List
            ON #tmp_tc_List(batch_id, timecard_header_id);

          SELECT @offset_rec_count = COUNT(DISTINCT batch_id)
          FROM   #tmp_tc_List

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
                     SUM(iif((emp.employee_type_id != 2
                              AND tcg.is_taxable = 1), tcg.g_gross, 0)) AS taxable_gross,
                     SUM(iif((emp.employee_type_id != 2
                              AND tcg.is_taxable = 0), tcg.g_gross, 0)) AS nontaxable_gross,
                     SUM(iif((emp.employee_type_id = 2), tcg.g_gross, 0)) AS corp_gross
          INTO       #tmp_batch_gross
          FROM       #tmp_tc_List ttc
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = ttc.timecard_header_id
                                                      AND tcg.is_deleted = 0
          INNER JOIN CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND emp.is_deleted = 0
          GROUP      BY
            ttc.batch_id

          --Expense Amount
          SELECT     ttc.batch_id AS batch_id,
                     SUM(tce.expense_amount) AS expense_amount,
                     SUM(iif((ed.is_taxable = 1
                              AND emp.employee_type_id != 2), tce.expense_amount, 0)) AS expense_taxable,
                     SUM(iif((ed.is_taxable = 0
                              AND emp.employee_type_id != 2), tce.expense_amount, 0)) AS expense_non_taxable,
                     SUM(iif((emp.employee_type_id = 2), tce.expense_amount, 0)) AS corp_expense
          INTO       #tmp_batch_expenses
          FROM       #tmp_tc_List ttc
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.tc_expense tce ON tce.timecard_header_id = ttc.timecard_header_id
                                               AND tce.is_deleted = 0
          INNER JOIN CapsPay.as_expense_definition ed ON ed.expense_definition_id = tce.expense_definition_id
                                                         AND ed.is_deleted = 0
          INNER JOIN CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND emp.is_deleted = 0
          GROUP      BY
            ttc.batch_id

          --Other Pay Amount
          SELECT     ttc.batch_id AS batch_id,
                     SUM(tco.other_pay_total_gross) AS other_pay_amount,
                     SUM(iif(emp.employee_type_id != 2, tco.other_pay_total_gross, 0)) AS other_pay_non_corp,
                     SUM(iif((emp.employee_type_id = 2), tco.other_pay_total_gross, 0)) AS other_pay_corp
          INTO       #tmp_batch_other_pay
          FROM       #tmp_tc_List ttc
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = ttc.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.tc_other_pay tco ON tco.timecard_header_id = ttc.timecard_header_id
                                                 AND tco.is_deleted = 0
          INNER JOIN CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND emp.is_deleted = 0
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

          SELECT          DISTINCT
                          proj.proj_name AS projectName,
                          pb.batch_id AS batchId,
                          pb.batch_status AS batchStatus,
                          format(pb.created_on, 'yyyy-MM-dd') AS batchCreatedDate,
                          format(ig.pay_date, 'yyyy-MM-dd') AS invoiceDateFrom,
                          format(pb.due_date, 'yyyy-MM-dd') AS dueDateFrom,
                          cl.am_customer_num AS customerNumber,
                          inv.invoice_num AS invoiceNumber,
                          isnull(bg.gross_amount, 0)
                          + isnull(be.expense_amount, 0)
                          + isnull(bo.other_pay_amount, 0) AS prTotal,
                          isnull(bg.gross_amount, 0)
                          + isnull(be.expense_amount, 0)
                          + isnull(bo.other_pay_amount, 0)
                          + isnull(bb.bill_amount, 0)
                          + isnull(bf.fringe_amount, 0) AS invoiceTotal,
                          cl.client_name AS clientName,
                          cont_type.contract_type AS jobProduct,
                          ISNULL(bg.taxable_gross,0) + ISNULL(be.expense_taxable,0)
                          + ISNULL(bo.other_pay_non_corp,0) AS taxableWages,
                          ISNULL(bg.nontaxable_gross,0)
                          + ISNULL(be.expense_non_taxable,0) AS nonTaxableWages,
                          ISNULL(bg.corp_gross,0) + ISNULL(be.corp_expense,0)
                          + ISNULL(bo.other_pay_corp,0) AS corporateWages,
                          bfl.first_work_date AS firstWorkDate,
                          bfl.last_work_date AS lastWorkDate,
                          NULL AS offsetRecordsCount,
                          '01-detail' AS detailType
          INTO            #tmp_result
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
          LEFT OUTER JOIN CapsPay.hg_contract_type cont_type ON cont_type.contract_type_id = proj.contract_type_id
          ORDER BY pb.Batch_Id DESC OFFSET @p_pageOffset ROWS FETCH NEXT @p_pageLimit ROWS ONLY

          INSERT INTO #tmp_result
          SELECT          DISTINCT
                          NULL AS project_name,
                          0 AS batch_id,
                          NULL AS batch_status,
                          NULL AS batch_created_date,
                          NULL AS invoice_date,
                          NULL AS batch_due_date,
                          NULL AS customer_number,
                          NULL AS invoice_number,
                          SUM(isnull(bg.gross_amount, 0)
                              + isnull(be.expense_amount, 0)
                              + isnull(bo.other_pay_amount, 0)) AS Total_payrolled,
                          SUM(isnull(bg.gross_amount, 0)
                              + isnull(be.expense_amount, 0)
                              + isnull(bo.other_pay_amount, 0)
                              + isnull(bb.bill_amount, 0)
                              + isnull(bf.fringe_amount, 0)) AS Total_Invoiced,
                          NULL AS client_name,
                          NULL AS job_product,
                          NULL AS taxable_wages,
                          NULL AS nontaxable_wages,
                          NULL AS corp_wages,
                          NULL AS first_work_date,
                          NULL AS last_work_date,
                          @offset_rec_count AS offset_rec_count,
                          '02-Totals' AS detail_type
          FROM            (SELECT DISTINCT
                                  batch_id
                           FROM   #tmp_tc_List) ttc
          LEFT OUTER JOIN #tmp_batch_gross bg ON bg.batch_id = ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_expenses be ON be.batch_id = ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_other_pay bo ON bo.batch_id = ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_bill bb ON bb.batch_id = ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_fringe bf ON bf.batch_id = ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_fl_date bfl ON bfl.batch_id = ttc.batch_id


		SET @sql='SELECT * FROM   #tmp_result ORDER BY detailType,'+ISNULL(@p_order_by,'batchId desc')

		EXECUTE sp_executesql @sql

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

          IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
            DROP TABLE #tmp_result
      -----------------------------------------------------
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

  GO
