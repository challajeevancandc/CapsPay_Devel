DROP PROCEDURE Capspay.Usp_batch_inquiry_list

Go

CREATE PROCEDURE [CapsPay].[usp_batch_inquiry_list] (@P_Office_Id           TINYINT,
                                                     @P_Invoice_Num         BIGINT,
                                                     @P_Batch_Id            BIGINT,
                                                     @P_Client_Id           INT,
                                                     @P_Project_Id          INT,
                                                     @P_Batch_Status        VARCHAR(15),
                                                     @P_All_Invoices        BIT,
                                                     @P_Inv_Pay_Date_From   DATE,
                                                     @P_Inv_Pay_Date_To     DATE,
                                                     @P_All_Created_Batches BIT,
                                                     @P_Batch_Created_From  DATE,
                                                     @P_Batch_Created_To    DATE,
                                                     @P_All_Due_Batches     BIT,
                                                     @P_Batch_Due_From      DATE,
                                                     @P_Batch_Due_To        DATE,
                                                     @P_Order_By            VARCHAR(100),
                                                     @P_Pageoffset          SMALLINT,
                                                     @P_Pagelimit           SMALLINT)
AS
    SET Nocount ON;
    SET TRAN Isolation Level READ Uncommitted;

  BEGIN
      /*Usage: Batch Enquiry Screen in the Main App*/
      BEGIN Try
          DECLARE @Offset_Rec_Count INT
          DECLARE @Sql NVARCHAR(4000)

          --Create Temp tables
          IF OBJECT_ID('tempdb..#tmp_tc_List') IS NOT NULL
            DROP TABLE #tmp_tc_list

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

          CREATE TABLE #tmp_tc_list
            (
               batch_id           BIGINT,
               timecard_header_id BIGINT
            )

          INSERT INTO #tmp_tc_list
          SELECT          DISTINCT
                          Pb.batch_id AS Batch_id,
                          Tch.timecard_header_id AS Timecard_header_id
          FROM            Capspay.Pa_Batch pb
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                    AND Inv.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Ig.is_deleted = 0
          WHERE           Pb.is_deleted = 0
                          AND (@P_Office_Id IS NULL
                                OR Ig.office_id = @P_Office_Id)
                          AND (@P_Invoice_Num IS NULL
                                OR Inv.invoice_num = @P_Invoice_Num)
                          AND (@P_Batch_Id IS NULL
                                OR Pb.batch_id = @P_Batch_Id)
                          AND (@P_Client_Id IS NULL
                                OR Cl.client_id = @P_Client_Id)
                          AND (@P_Project_Id IS NULL
                                OR Proj.project_id = @P_Project_Id)
                          AND (@P_Batch_Status = '*'
                                OR iif(@P_Batch_Status = 'Open', iif(Pb.batch_status IN ('open', 'pre-invoiced', 'approved'), 1, 0), iif(Pb.batch_status IN ('invoiced', 'sent'), 1, 0)) = 1)
                          AND (@P_All_Invoices = 1
                                OR (Ig.pay_date BETWEEN @P_Inv_Pay_Date_From AND @P_Inv_Pay_Date_To))
                          AND (@P_All_Created_Batches = 1
                                OR (Pb.created_on BETWEEN @P_Batch_Created_From AND @P_Batch_Created_To))
                          AND (@P_All_Due_Batches = 1
                                OR (Pb.due_date BETWEEN @P_Batch_Due_From AND @P_Batch_Due_To))

          CREATE INDEX Ix_tmp_tc_list
            ON #tmp_tc_list(batch_id, timecard_header_id);

          SELECT @Offset_Rec_Count = COUNT(DISTINCT batch_id)
          FROM   #tmp_tc_list

          --First and Last Work Date By Batch
          SELECT     Ttc.batch_id AS Batch_id,
                     MIN(Tcd.g_date) AS First_work_date,
                     MAX(Tcd.g_date) AS Last_work_date
          INTO       #tmp_batch_fl_date
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Ttc.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Ttc.timecard_header_id
                                                    AND Tcd.is_deleted = 0
          GROUP      BY
            Ttc.batch_id

          --Gross Amount
          SELECT     Ttc.batch_id AS Batch_id,
                     SUM(Tcg.g_gross) AS Gross_amount,
                     SUM(iif((Emp.employee_type_id != 2
                              AND Tcg.is_taxable = 1), Tcg.g_gross, 0)) AS Taxable_gross,
                     SUM(iif((Emp.employee_type_id != 2
                              AND Tcg.is_taxable = 0), Tcg.g_gross, 0)) AS Nontaxable_gross,
                     SUM(iif((Emp.employee_type_id = 2), Tcg.g_gross, 0)) AS Corp_gross
          INTO       #tmp_batch_gross
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Ttc.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Ttc.timecard_header_id
                                                      AND Tcg.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                             AND Proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                   AND Cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Cl_emp.eor_employee_id
                                                    AND Emp.is_deleted = 0
          GROUP      BY
            Ttc.batch_id

          --Expense Amount
          SELECT     Ttc.batch_id AS Batch_id,
                     SUM(Tce.expense_amount) AS Expense_amount,
                     SUM(iif((Ed.is_taxable = 1
                              AND Emp.employee_type_id != 2), Tce.expense_amount, 0)) AS Expense_taxable,
                     SUM(iif((Ed.is_taxable = 0
                              AND Emp.employee_type_id != 2), Tce.expense_amount, 0)) AS Expense_non_taxable,
                     SUM(iif((Emp.employee_type_id = 2), Tce.expense_amount, 0)) AS Corp_expense
          INTO       #tmp_batch_expenses
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Ttc.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Expense tce ON Tce.timecard_header_id = Ttc.timecard_header_id
                                               AND Tce.is_deleted = 0
          INNER JOIN Capspay.As_Expense_Definition ed ON Ed.expense_definition_id = Tce.expense_definition_id
                                                         AND Ed.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                             AND Proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                   AND Cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Cl_emp.eor_employee_id
                                                    AND Emp.is_deleted = 0
          GROUP      BY
            Ttc.batch_id

          --Other Pay Amount
          SELECT     Ttc.batch_id AS Batch_id,
                     SUM(Tco.other_pay_total_gross) AS Other_pay_amount,
                     SUM(iif(Emp.employee_type_id != 2, Tco.other_pay_total_gross, 0)) AS Other_pay_non_corp,
                     SUM(iif((Emp.employee_type_id = 2), Tco.other_pay_total_gross, 0)) AS Other_pay_corp
          INTO       #tmp_batch_other_pay
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Ttc.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Ttc.timecard_header_id
                                                 AND Tco.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                             AND Proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                   AND Cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Cl_emp.eor_employee_id
                                                    AND Emp.is_deleted = 0
          GROUP      BY
            Ttc.batch_id

          --Bill Amount
          SELECT     Ttc.batch_id AS Batch_id,
                     SUM(Tcb.amount) AS Bill_amount
          INTO       #tmp_batch_bill
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Vw_Timecard_Billing tcb ON Tcb.timecard_header_id = Ttc.timecard_header_id
                                                        AND Tcb.is_deleted = 0
          GROUP      BY
            Ttc.batch_id

          --Fringe Amount
          SELECT     Ttc.batch_id AS Batch_id,
                     SUM(Tcf.fringe_amount) AS Fringe_amount
          INTO       #tmp_batch_fringe
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_Fringe tcf ON Tcf.timecard_header_id = Ttc.timecard_header_id
                                              AND Tcf.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line frl ON Frl.fr_fringe_line_id = Tcf.fr_fringe_line_id
                                                   AND Frl.is_bill_to_client = 1
                                                   AND Frl.is_deleted = 0
          GROUP      BY
            Ttc.batch_id

          SELECT          DISTINCT
                          Proj.proj_name AS Projectname,
                          Pb.batch_id AS Batchid,
                          iif(Ig.is_finalized = 1
                              AND Ig.is_sent_to_accounting = 0, 'Invoiced', iif(Ig.is_finalized = 0, 'Pre-Invoiced', iif(Ig.is_sent_to_accounting = 1, 'Sent to GL',
                                                                                                                     iif(Pb.batch_status = 'Submitted', 'Submitted to CAPS',
                          iif(Pb.batch_status = 'Sent', 'Imported', Pb.batch_status))))) AS Batchstatus,
                          Pb.batch_status AS Batchstatus,
                          format(Pb.created_on, 'yyyy-MM-dd') AS Batchcreateddate,
                          format(Ig.pay_date, 'yyyy-MM-dd') AS Invoicedatefrom,
                          format(Pb.due_date, 'yyyy-MM-dd') AS Duedatefrom,
                          Cl.am_customer_num AS Customernumber,
                          Inv.invoice_num AS Invoicenumber,
                          isnull(Bg.gross_amount, 0)
                          + isnull(Be.expense_amount, 0)
                          + isnull(Bo.other_pay_amount, 0) AS Prtotal,
                          isnull(Bg.gross_amount, 0)
                          + isnull(Be.expense_amount, 0)
                          + isnull(Bo.other_pay_amount, 0)
                          + isnull(Bb.bill_amount, 0)
                          + isnull(Bf.fringe_amount, 0) AS Invoicetotal,
                          Cl.client_name AS Clientname,
                          Cont_type.contract_type AS Jobproduct,
                          isnull(Bg.taxable_gross, 0)
                          + isnull(Be.expense_taxable, 0)
                          + isnull(Bo.other_pay_non_corp, 0) AS Taxablewages,
                          isnull(Bg.nontaxable_gross, 0)
                          + isnull(Be.expense_non_taxable, 0) AS Nontaxablewages,
                          isnull(Bg.corp_gross, 0)
                          + isnull(Be.corp_expense, 0)
                          + isnull(Bo.other_pay_corp, 0) AS Corporatewages,
                          Bfl.first_work_date AS Firstworkdate,
                          Bfl.last_work_date AS Lastworkdate,
                          NULL AS Offsetrecordscount,
                          '01-detail' AS Detailtype
          INTO            #tmp_result
          FROM            #tmp_tc_list ttc
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Ttc.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                    AND Inv.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Ig.is_deleted = 0
          LEFT OUTER JOIN #tmp_batch_gross bg ON Bg.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_expenses be ON Be.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_other_pay bo ON Bo.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_bill bb ON Bb.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_fringe bf ON Bf.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_fl_date bfl ON Bfl.batch_id = Ttc.batch_id
          LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
          ORDER           BY
            Pb.batch_id DESC Offset @P_Pageoffset Rows FETCH Next @P_Pagelimit Rows ONLY
            
          INSERT INTO #tmp_result
          SELECT          DISTINCT
                          NULL AS Project_name,
                          0 AS Batch_id,
                          NULL AS Batch_status,
                          NULL AS Batch_created_date,
                          NULL AS Invoice_date,
                          NULL AS Batch_due_date,
                          NULL AS Customer_number,
                          NULL AS Invoice_number,
                          SUM(isnull(Bg.gross_amount, 0)
                              + isnull(Be.expense_amount, 0)
                              + isnull(Bo.other_pay_amount, 0)) AS Total_payrolled,
                          SUM(isnull(Bg.gross_amount, 0)
                              + isnull(Be.expense_amount, 0)
                              + isnull(Bo.other_pay_amount, 0)
                              + isnull(Bb.bill_amount, 0)
                              + isnull(Bf.fringe_amount, 0)) AS Total_invoiced,
                          NULL AS Client_name,
                          NULL AS Job_product,
                          NULL AS Taxable_wages,
                          NULL AS Nontaxable_wages,
                          NULL AS Corp_wages,
                          NULL AS First_work_date,
                          NULL AS Last_work_date,
                          @Offset_Rec_Count AS Offset_rec_count,
                          '02-Totals' AS Detail_type
          FROM            (SELECT DISTINCT
                                  batch_id
                           FROM   #tmp_tc_list) ttc
          LEFT OUTER JOIN #tmp_batch_gross bg ON Bg.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_expenses be ON Be.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_other_pay bo ON Bo.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_bill bb ON Bb.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_fringe bf ON Bf.batch_id = Ttc.batch_id
          LEFT OUTER JOIN #tmp_batch_fl_date bfl ON Bfl.batch_id = Ttc.batch_id

          SET @Sql='SELECT * FROM   #tmp_result ORDER BY detailType,'
                   + isnull(@P_Order_By, 'batchId desc')

          EXECUTE sp_executesql
            @Sql

          --Drop temp tables
          IF OBJECT_ID('tempdb..#tmp_tc_List') IS NOT NULL
            DROP TABLE #tmp_tc_list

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
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
