SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
      IF (@P_Invoice_Num IS NULL
          AND @P_Batch_Id IS NULL
          AND @P_Client_Id IS NULL
          AND @P_Project_Id IS NULL
          AND @P_Inv_Pay_Date_From IS NULL
          AND @P_Inv_Pay_Date_To IS NULL
          AND @P_Batch_Created_From IS NULL
          AND @P_Batch_Created_To IS NULL
          AND @P_Batch_Due_From IS NULL
          AND @P_Batch_Due_To IS NULL)
        BEGIN
            RETURN;
        END;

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

          IF OBJECT_ID('tempdb..#tmp_batch_fee') IS NOT NULL
            DROP TABLE #tmp_batch_fee

          IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
            DROP TABLE #tmp_result

		  IF OBJECT_ID('tempdb..#tmp_tc_count') IS NOT NULL
            DROP TABLE #tmp_tc_count
			
          CREATE TABLE #tmp_tc_list
            (
               Batch_id           BIGINT,
               Timecard_header_id BIGINT
            )

          INSERT INTO #tmp_tc_list
          SELECT          DISTINCT
                          Pb.Batch_id AS Batch_id,
                          Tch.Timecard_header_id AS Timecard_header_id
          FROM            Capspay.Pa_batch pb
          LEFT OUTER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                            AND Tch.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                     AND Proj.Is_deleted = 0
          INNER JOIN      Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                  AND Cl.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                    AND Inv.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Inv.Invoice_group_id
                                                         AND Ig.Is_deleted = 0
          WHERE           Pb.Is_deleted = 0
                          AND (@P_Office_Id IS NULL
                                OR Ig.Office_id = @P_Office_Id)
                          AND (@P_Invoice_Num IS NULL
                                OR Inv.Invoice_num = @P_Invoice_Num)
                          AND (@P_Batch_Id IS NULL
                                OR Pb.Batch_id = @P_Batch_Id)
                          AND (@P_Client_Id IS NULL
                                OR Cl.Client_id = @P_Client_Id)
                          AND (@P_Project_Id IS NULL
                                OR Proj.Project_id = @P_Project_Id)
                          AND (@P_Batch_Status = 'All'
                                OR iif(@P_Batch_Status = 'Open', iif(Pb.Batch_status IN ('open', 'pre-invoiced', 'approved'), 1, 0), iif(Pb.Batch_status IN ('invoiced', 'sent'), 1, 0)) = 1)
                          AND (@P_All_Invoices = 1
                                OR (Ig.Pay_date BETWEEN @P_Inv_Pay_Date_From AND @P_Inv_Pay_Date_To))
                          AND (@P_All_Created_Batches = 1
                                OR (CONVERT(DATE, Pb.Created_on) BETWEEN @P_Batch_Created_From AND @P_Batch_Created_To))
                          AND (@P_All_Due_Batches = 1
                                OR (Pb.Due_date BETWEEN @P_Batch_Due_From AND @P_Batch_Due_To))

          CREATE INDEX Ix_tmp_tc_list
            ON #tmp_tc_list(Batch_id, Timecard_header_id);

          SELECT @Offset_Rec_Count = COUNT(DISTINCT Batch_id)
          FROM   #tmp_tc_list

/* -- Original
          --First and Last Work Date By Batch
          SELECT     Ttc.Batch_id AS Batch_id,
                     MIN(isnull(Tcg.Work_start_date, Tcd.G_date)) AS First_work_date,
                     MAX(isnull(Tcg.Work_end_date, Tcd.G_date)) AS Last_work_date
          INTO       #tmp_batch_fl_date
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
                                                       AND Tch.Is_deleted = 0
          INNER JOIN Capspay.Tc_timecard_day tcd ON Tcd.Timecard_header_id = tch.Timecard_Header_Id
                                                    AND Tcd.Is_deleted = 0
          INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.Timecard_header_id = tch.Timecard_Header_Id
													  AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                      AND Tcd.Is_deleted = 0
          GROUP      BY
            Ttc.Batch_id
*/
		;WITH FirstandLastDay
			AS
			(
					  SELECT     Ttc.Batch_id AS Batch_id,
								 isnull(Tcg.Work_start_date, Tcd.G_date) AS First_work_date,
								 isnull(Tcg.Work_end_date, Tcd.G_date) AS Last_work_date
	
					  FROM       #tmp_tc_list ttc
					  INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
																   AND Tch.Is_deleted = 0
					  INNER JOIN Capspay.Tc_timecard_day tcd ON Tcd.Timecard_header_id = tch.Timecard_Header_Id
																AND Tcd.Is_deleted = 0
					  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.Timecard_header_id = tch.Timecard_Header_Id
																  AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
																  AND Tcd.Is_deleted = 0
			)
			SELECT Batch_id,
					MIN(First_work_date) AS First_work_date,
					MAX(Last_work_date) AS Last_work_date
					
			INTO       #tmp_batch_fl_date
				FROM FirstandLastDay
				GROUP BY Batch_id

/* -- Original
          --Gross Amount
          SELECT          Ttc.Batch_id AS Batch_id,
                          SUM(Tcg.G_gross) AS Gross_amount,
                          SUM(iif((Emp.Employee_type_id != 2
                                   AND Tcg.Is_taxable = 1), Tcg.G_gross, 0)) AS Taxable_gross,
                          SUM(iif((Emp.Employee_type_id != 2
                                   AND Tcg.Is_taxable = 0), Tcg.G_gross, 0)) AS Nontaxable_gross,
                          SUM(iif((Emp.Employee_type_id = 2), Tcg.G_gross, 0)) AS Corp_gross
          INTO            #tmp_batch_gross
          FROM            #tmp_tc_list ttc
          INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
          INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON Tcg.Timecard_header_id = Ttc.Timecard_header_id
                                                           AND Tcg.Is_deleted = 0
          INNER JOIN      Capspay.Em_project_employee proj_emp ON Proj_emp.Project_employee_id = Tch.Project_employee_id
                                                                  AND Proj_emp.Is_deleted = 0
          INNER JOIN      Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Proj_emp.Employee_id
                                                        AND Cl_emp.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Cl_emp.Eor_employee_id
                                                         AND Emp.Is_deleted = 0
          GROUP           BY
            Ttc.Batch_id
*/
		 ; WITH grossinfo
		 AS
		 (
		  SELECT          Ttc.Batch_id AS Batch_id,
								  Tcg.G_gross AS Gross_amount,
								  iif((Emp.Employee_type_id != 2
										   AND Tcg.Is_taxable = 1), Tcg.G_gross, 0) AS Taxable_gross,
								  iif((Emp.Employee_type_id != 2
										   AND Tcg.Is_taxable = 0), Tcg.G_gross, 0) AS Nontaxable_gross,
								  iif((Emp.Employee_type_id = 2), Tcg.G_gross, 0) AS Corp_gross
				  FROM            #tmp_tc_list ttc
				  INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
																	AND Tch.Is_deleted = 0
				  INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON Tcg.Timecard_header_id = Ttc.Timecard_header_id
																   AND Tcg.Is_deleted = 0
				  INNER JOIN      Capspay.Em_project_employee proj_emp ON Proj_emp.Project_employee_id = Tch.Project_employee_id
																		  AND Proj_emp.Is_deleted = 0
				  INNER JOIN      Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Proj_emp.Employee_id
																AND Cl_emp.Is_deleted = 0
				  LEFT OUTER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Cl_emp.Eor_employee_id
																 AND Emp.Is_deleted = 0

		)
		SELECT Batch_id , 
				SUM(Gross_amount) AS Gross_amount ,
				SUM(Taxable_gross) AS Taxable_gross , 
				SUM(Nontaxable_gross) AS Nontaxable_gross,
				SUM(Corp_gross) AS Corp_gross
	    INTO            #tmp_batch_gross
			FROM grossinfo
		GROUP BY Batch_id

/* -- Original
          --Expense Amount
          SELECT          Ttc.Batch_id AS Batch_id,
                          SUM(CONVERT(DECIMAL(13, 4), format(Tce.Expense_amount, '0.00'))) AS Expense_amount,
                          SUM(iif((Ed.Is_taxable = 1
                                   AND Emp.Employee_type_id != 2), Tce.Expense_amount, 0)) AS Expense_taxable,
                          SUM(iif((Ed.Is_taxable = 0
                                   AND Emp.Employee_type_id != 2), Tce.Expense_amount, 0)) AS Expense_non_taxable,
                          SUM(iif((Emp.Employee_type_id = 2), Tce.Expense_amount, 0)) AS Corp_expense
          INTO            #tmp_batch_expenses
          FROM            #tmp_tc_list ttc
          INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                                                            AND isnull(Tch.Timecard_type_id, 0) != 5
          INNER JOIN      CapsPay.vw_tc_expense tce ON Tce.Timecard_header_id = Ttc.Timecard_header_id
                                                    AND Tce.Is_deleted = 0
          INNER JOIN      Capspay.As_expense_definition ed ON Ed.Expense_definition_id = Tce.Expense_definition_id
                                                              AND Ed.Is_deleted = 0
          INNER JOIN      Capspay.Em_project_employee proj_emp ON Proj_emp.Project_employee_id = Tch.Project_employee_id
                                                                  AND Proj_emp.Is_deleted = 0
          INNER JOIN      Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Proj_emp.Employee_id
                                                        AND Cl_emp.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Cl_emp.Eor_employee_id
                                                         AND Emp.Is_deleted = 0
          GROUP           BY
            Ttc.Batch_id
*/
		; WITH batchexpenses
			AS
			(
			          SELECT          Ttc.Batch_id AS Batch_id,
                          CONVERT(DECIMAL(13, 4), format(Tce.Expense_amount, '0.00')) AS Expense_amount,
                          iif((Ed.Is_taxable = 1
                                   AND Emp.Employee_type_id != 2), Tce.Expense_amount, 0) AS Expense_taxable,
                          iif((Ed.Is_taxable = 0
                                   AND Emp.Employee_type_id != 2), Tce.Expense_amount, 0) AS Expense_non_taxable,
                          iif((Emp.Employee_type_id = 2), Tce.Expense_amount, 0) AS Corp_expense

          FROM            #tmp_tc_list ttc
          INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                                                            AND isnull(Tch.Timecard_type_id, 0) != 5
          INNER JOIN      CapsPay.vw_tc_expense tce ON Tce.Timecard_header_id = Ttc.Timecard_header_id
                                                    AND Tce.Is_deleted = 0
          INNER JOIN      Capspay.As_expense_definition ed ON Ed.Expense_definition_id = Tce.Expense_definition_id
                                                              AND Ed.Is_deleted = 0
          INNER JOIN      Capspay.Em_project_employee proj_emp ON Proj_emp.Project_employee_id = Tch.Project_employee_id
                                                                  AND Proj_emp.Is_deleted = 0
          INNER JOIN      Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Proj_emp.Employee_id
                                                        AND Cl_emp.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Cl_emp.Eor_employee_id
                                                         AND Emp.Is_deleted = 0
			)
		SELECT Batch_id,
				SUM(Expense_amount) AS Expense_amount,
				SUM(Expense_taxable) AS Expense_taxable,
				SUM(Expense_taxable) AS Expense_non_taxable,
				SUM(Corp_expense) AS Corp_expense
		INTO            #tmp_batch_expenses
			FROM batchexpenses 
		GROUP  BY Batch_id
          
/* -- original 		  
			--Other Pay Amount
          SELECT          Ttc.Batch_id AS Batch_id,
                          SUM(Tco.Other_pay_total_gross) AS Other_pay_amount,
                          SUM(iif(Emp.Employee_type_id != 2, Tco.Other_pay_total_gross, 0)) AS Other_pay_non_corp,
                          SUM(iif((Emp.Employee_type_id = 2), Tco.Other_pay_total_gross, 0)) AS Other_pay_corp
          INTO            #tmp_batch_other_pay
          FROM            #tmp_tc_list ttc
          INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                                                            AND isnull(Tch.Timecard_type_id, 0) != 5
          INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON Tco.Timecard_header_id = Ttc.Timecard_header_id
                                                      AND Tco.Is_deleted = 0
          INNER JOIN      Capspay.Em_project_employee proj_emp ON Proj_emp.Project_employee_id = Tch.Project_employee_id
                                                                  AND Proj_emp.Is_deleted = 0
          INNER JOIN      Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Proj_emp.Employee_id
                                                        AND Cl_emp.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Cl_emp.Eor_employee_id
                                                         AND Emp.Is_deleted = 0
          GROUP           BY
            Ttc.Batch_id
*/
			;WITH otherpayamount
			AS
			(
					SELECT          Ttc.Batch_id AS Batch_id,
									  Tco.Other_pay_total_gross AS Other_pay_amount,
									  iif(Emp.Employee_type_id != 2, Tco.Other_pay_total_gross, 0)AS Other_pay_non_corp,
									  iif((Emp.Employee_type_id = 2), Tco.Other_pay_total_gross, 0) AS Other_pay_corp

					  FROM            #tmp_tc_list ttc
					  INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Ttc.Timecard_header_id
																		AND Tch.Is_deleted = 0
																		AND isnull(Tch.Timecard_type_id, 0) != 5
					  INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON Tco.Timecard_header_id = Ttc.Timecard_header_id
																  AND Tco.Is_deleted = 0
					  INNER JOIN      Capspay.Em_project_employee proj_emp ON Proj_emp.Project_employee_id = Tch.Project_employee_id
																			  AND Proj_emp.Is_deleted = 0
					  INNER JOIN      Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Proj_emp.Employee_id
																	AND Cl_emp.Is_deleted = 0
					  LEFT OUTER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Cl_emp.Eor_employee_id
																	 AND Emp.Is_deleted = 0

			)
			SELECT Batch_id,
					SUM(Other_pay_amount) AS Other_pay_amount,
					SUM(Other_pay_non_corp) AS Other_pay_non_corp,
					SUM(Other_pay_corp) AS Other_pay_corp
				INTO            #tmp_batch_other_pay
			FROM otherpayamount 
				  GROUP  BY Batch_id
/* -- original
       --Bill Amount
	     SELECT    Ttc.Batch_id AS Batch_id,
                     SUM(Tcb.Amount) AS Bill_amount
          INTO       #tmp_batch_bill
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Vw_timecard_billing tcb ON Tcb.Timecard_header_id = Ttc.Timecard_header_id
                                                        AND Tcb.Is_deleted = 0
		 GROUP      BY
            Ttc.Batch_id
*/	 
       --Bill Amount
          ;WITH billinginfo
		  AS
          (		  SELECT Ttc.Batch_id AS Batch_id,
                     Tcb.Amount AS Bill_amount
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Vw_timecard_billing tcb ON Tcb.Timecard_header_id = Ttc.Timecard_header_id
                                                        AND Tcb.Is_deleted = 0
			--GROUP      BY Ttc.Batch_id,Tcb.Amount            
																	)
		  
		  SELECT     Batch_id,
                     SUM(Bill_amount) AS Bill_amount
          INTO       #tmp_batch_bill
          FROM       billinginfo ttc
          GROUP      BY
            Batch_id


          --Fringe Amount
          SELECT     Ttc.Batch_id AS Batch_id,
                     SUM(Tcf.Fringe_amount) AS Fringe_amount
          INTO       #tmp_batch_fringe
          FROM       #tmp_tc_list ttc
          INNER JOIN Capspay.Tc_fringe tcf ON Tcf.Timecard_header_id = Ttc.Timecard_header_id
                                              AND Tcf.Is_deleted = 0
          INNER JOIN Capspay.Fr_fringe_line frl ON Frl.Fr_fringe_line_id = Tcf.Fr_fringe_line_id
                                                   AND Frl.Is_bill_to_client = 1 AND frl.Is_Info_Only=0
                                                   --AND Frl.Is_deleted = 0
										 /*removed is_deleted=0, because used fringe lines deleted */
          GROUP      BY
            Ttc.Batch_id

          --Fee Only Batches
          SELECT     Pb_billing.Batch_id,
                     SUM(Pb_billing.Amount) AS Bill_amount
          INTO       #tmp_batch_fee
          FROM       Capspay.Pa_batch_billing pb_billing
          INNER JOIN (SELECT DISTINCT
                             Batch_id
                      FROM   #tmp_tc_list) ttc ON Ttc.Batch_id = Pb_billing.Batch_id
          WHERE      Pb_billing.Is_deleted = 0
          GROUP      BY
            Pb_billing.Batch_id

          --No. of Timecard in Batches
		  SELECT batch_id,
                 COUNT(timecard_header_id) AS num_cards
          INTO   #tmp_tc_count
          FROM   #tmp_tc_list
          GROUP  BY
            batch_id 
		  
		  SELECT          DISTINCT
                          Proj.Proj_name AS Projectname,
                          Pb.Batch_id AS Batchid,
                          iif(Ig.Is_finalized = 1
                              AND Ig.Is_sent_to_accounting = 0, 'Invoiced', iif(Ig.Is_finalized = 0, 'Pre-Invoiced', iif(Ig.Is_sent_to_accounting = 1, 'Sent to GL',
                                                                                                                     iif(Pb.Batch_status = 'Submitted', 'Submitted to CAPS',
                          iif(Pb.Batch_status = 'Sent', 'Imported', Pb.Batch_status))))) AS Batchstatus,
						  tcc.num_cards AS timecardCount,
                          format(Pb.Created_On, 'yyyy-MM-dd HH:mm:ss') AS Batchcreateddate,
                          format(Ig.Pay_date, 'yyyy-MM-dd') AS Invoicedatefrom,
                          format(Pb.Due_date, 'yyyy-MM-dd') AS Duedatefrom,
                          Cl.Am_customer_num AS Customernumber,
                          Inv.Invoice_num AS Invoicenumber,
                          isnull(Bg.Gross_amount, 0)
                          + isnull(Be.Expense_amount, 0)
                          + isnull(Bo.Other_pay_amount, 0) AS Prtotal,
                          isnull(Bg.Gross_amount, 0)
                          + isnull(Be.Expense_amount, 0)
                          + isnull(Bo.Other_pay_amount, 0)
                          + isnull(Bb.Bill_amount, 0)
                          + isnull(Bf.Fringe_amount, 0)
                          + isnull(Bfbill.Bill_amount, 0) AS Invoicetotal,
                          Cl.Client_name AS Clientname,
                          Cont_type.Contract_type AS Jobproduct,
                          isnull(Bg.Taxable_gross, 0)
                          + isnull(Be.Expense_taxable, 0)
                          + isnull(Bo.Other_pay_non_corp, 0) AS Taxablewages,
                          isnull(Bg.Nontaxable_gross, 0)
                          + isnull(Be.Expense_non_taxable, 0) AS Nontaxablewages,
                          isnull(Bg.Corp_gross, 0)
                          + isnull(Be.Corp_expense, 0)
                          + isnull(Bo.Other_pay_corp, 0) AS Corporatewages,
                          isnull(Bfl.First_work_date, Pb.Work_start_date) AS Firstworkdate,
                          isnull(Bfl.Last_work_date, Pb.Work_start_date) AS Lastworkdate,
                          isnull(Ig.Is_check_numbers_assigned, 0) AS Ischecknumbersassigned,
                          iif(Pb.Batch_type = 'Adjustment'
                               OR Pb.Batch_type = 'Reissue-Checks', 1, 0) AS Isadjustment,
                          NULL AS Offsetrecordscount,
                          '01-detail' AS Detailtype
          INTO            #tmp_result
          FROM            #tmp_tc_list ttc
          INNER JOIN      Capspay.Pa_batch pb ON Pb.Batch_id = Ttc.Batch_id
                                                 AND Pb.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                     AND Proj.Is_deleted = 0
          INNER JOIN      Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                  AND Cl.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                    AND Inv.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Inv.Invoice_group_id
                                                         AND Ig.Is_deleted = 0
          LEFT OUTER JOIN #tmp_tc_count tcc ON tcc.Batch_id = ttc.Batch_id
		  LEFT OUTER JOIN #tmp_batch_gross bg ON Bg.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_expenses be ON Be.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_other_pay bo ON Bo.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_bill bb ON Bb.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_fringe bf ON Bf.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_fl_date bfl ON Bfl.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_fee bfbill ON Bfbill.Batch_id = Pb.Batch_id
          LEFT OUTER JOIN Capspay.Hg_contract_type cont_type ON Cont_type.Contract_type_id = Proj.Contract_type_id
          ORDER           BY
            Pb.Batch_id DESC Offset @P_Pageoffset Rows FETCH Next @P_Pagelimit Rows Only
            
          INSERT INTO #tmp_result
          SELECT          DISTINCT
                          NULL AS Project_name,
                          0 AS Batch_id,
                          NULL AS Batch_status,
						  0 AS timecardCount,
                          NULL AS Batch_created_date,
                          NULL AS Invoice_date,
                          NULL AS Batch_due_date,
                          0 AS Customer_number,
                          0 AS Invoice_number,
                          SUM(isnull(Bg.Gross_amount, 0)
                              + isnull(Be.Expense_amount, 0)
                              + isnull(Bo.Other_pay_amount, 0)) AS Total_payrolled,
                          SUM(isnull(Bg.Gross_amount, 0)
                              + isnull(Be.Expense_amount, 0)
                              + isnull(Bo.Other_pay_amount, 0)
                              + isnull(Bb.Bill_amount, 0)
                              + isnull(Bf.Fringe_amount, 0)
                              + isnull(Bfbill.Bill_amount, 0)) AS Total_invoiced,
                          0 AS Client_name,
                          NULL AS Job_product,
                          NULL AS Taxable_wages,
                          NULL AS Nontaxable_wages,
                          NULL AS Corp_wages,
                          NULL AS First_work_date,
                          NULL AS Last_work_date,
                          0 AS Ischecknumbersassigned,
                          0 AS Isadjustment,
                          @Offset_Rec_Count AS Offset_rec_count,
                          '02-Totals' AS Detail_type
          FROM            (SELECT DISTINCT
                                  Batch_id
                           FROM   #tmp_tc_list) ttc
          LEFT OUTER JOIN #tmp_batch_gross bg ON Bg.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_expenses be ON Be.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_other_pay bo ON Bo.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_bill bb ON Bb.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_fringe bf ON Bf.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_fl_date bfl ON Bfl.Batch_id = Ttc.Batch_id
          LEFT OUTER JOIN #tmp_batch_fee bfbill ON Bfbill.Batch_id = Ttc.Batch_id

          SET @Sql='SELECT * FROM   #tmp_result ORDER BY detailType,'
                   + isnull(@P_Order_By, 'batchId desc')

          EXECUTE Sp_executesql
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

          IF OBJECT_ID('tempdb..#tmp_batch_fee') IS NOT NULL
            DROP TABLE #tmp_batch_fee

          IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
            DROP TABLE #tmp_result
		  
		  IF OBJECT_ID('tempdb..#tmp_tc_count') IS NOT NULL
            DROP TABLE #tmp_tc_count
      -----------------------------------------------------
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
GO

