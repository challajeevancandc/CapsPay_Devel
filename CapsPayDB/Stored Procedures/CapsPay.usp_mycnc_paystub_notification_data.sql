SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE CapsPay.usp_mycnc_paystub_notification_data @P_Check_Date DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  DECLARE @V_Check_Date DATE = ISNULL(@P_Check_Date,GETDATE());
	  
      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      CREATE TABLE #tmp_results
        (  empName VARCHAR(300) NULL,
		   projecttitle   VARCHAR(50),
		   checkDate        DATE,
		   weekEndingDate DATE,
		   ssn varchar(20),
		   paySheetId BIGINT
        );

            INSERT INTO #tmp_results
			(empName
		    ,projecttitle
		    ,checkDate
		    ,weekEndingDate
			,ssn
			,paySheetId)

            SELECT     DISTINCT ps.payee,
			           proj.proj_name AS projectTitle,       
					   ps.pay_date AS payDate,
					   CONVERT(DATE, NULL) AS weekEndingDate,
					   ps.ssn,
					   ps.Pay_Sheet_Id
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps WITH (INDEX (IX_Ps_Pay_Sheet_Ssn_Is_Deleted)) ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
			INNER JOIN CapsPay.Pr_Invoice inv on inv.Invoice_Group_Id = ig.Invoice_Group_Id and inv.is_deleted=0
			INNER JOIN CapsPay.Pa_Batch pb on pb.Invoice_Id = inv.Invoice_Id and pb.is_deleted=0
			LEFT JOIN CapsPay.Ps_Pay_Sheet ops ON ops.Pay_Sheet_Reprint_Id = ps.Pay_Sheet_Id AND ops.Is_Deleted=0
			INNER JOIN CapsPay.eo_eor_employee_master empm on empm.ssn=ps.ssn and empm.is_deleted=0
            WHERE       ig.Is_Sent_To_Accounting = 1
                       AND ps.is_deleted = 0
					   AND ops.Pay_Sheet_Id IS NULL
					   AND ISNULL(pp.payment_status,'')!='V'
                       AND ig.is_deleted = 0
                       AND pp.is_deleted = 0
					   AND ps.Check_Number IS NOT NULL
					   AND ISNULL(empm.Paystub_Notification_Opt_In,0)=1
					   AND ISNULL(ps.ECAD,ps.pay_date)=@V_Check_Date
					   AND
					   (CASE WHEN ps.Is_Do_Not_Display_Checks=1 THEN 0 
					        WHEN pb.Batch_Type='Adjustment' AND ps.Net_Amount=0 THEN 0 ELSE 1 END) =1
					   ORDER BY payDate DESC

		CREATE CLUSTERED INDEX IX_tempPaysheetId ON #tmp_results ([paysheetid]);

		Create table #tmp_gross_details
		(paysheetid INT,
		 work_end_date date)

			  Insert Into #tmp_gross_details
			  (paysheetid,
			   work_end_date)
			  SELECT     tch.Pay_Sheet_Id,
						 tcg.Work_End_Date
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0

			  CREATE CLUSTERED INDEX IX_#tmp_gross_details_PaysheetId ON #tmp_gross_details (paysheetid);

            UPDATE Rs
            SET    rs.weekEndingDate = DATEADD(DAY, 7 - DATEPART(WEEKDAY, a.work_end_date), a.work_end_date)
            FROM   #tmp_results rs
                   JOIN (SELECT res.paysheetid,
                                MAX(res.work_end_date) AS Work_End_Date
                         FROM   #tmp_gross_details res
                         GROUP  BY
                          res.paysheetid) AS a ON a.paysheetid = rs.paysheetid;

			UPDATE #tmp_results
			SET weekEndingDate=checkDate
			WHERE weekEndingDate IS NULL;
	  
      SELECT empName
		    ,projecttitle
		    ,checkDate
		    ,weekEndingDate
			,ssn
      FROM   #tmp_results
	  ORDER BY checkDate DESC

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details;
  END;