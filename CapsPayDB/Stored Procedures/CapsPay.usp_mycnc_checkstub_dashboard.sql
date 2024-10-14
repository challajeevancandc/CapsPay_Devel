
CREATE PROCEDURE CapsPay.usp_mycnc_checkstub_dashboard @P_SSN VARCHAR(9), @P_START_Date DATE, @P_End_Date DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  Declare @V_SSN Varchar(9) = @P_SSN;
	  Declare @V_Start_Date DATE = @P_START_Date;
	  Declare @V_End_Date DATE = @P_END_DATE;

	  if (@V_SSN is null)
	  Begin
	  Select 'SSN is a mandatory parameter, it can not be null' as ErrorMessage;

	  Return;
	  END;

	  SET @V_End_Date = ISNULL(@V_End_Date,@V_Start_Date);
	  
      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      CREATE TABLE #tmp_results
        (  paysheetid     INT,
           checknumber    BIGINT,
           paydate        DATE,
           workEndDate    DATE,
           checkamount    DECIMAL(18, 2),
           checkgross     DECIMAL(20, 6),
           projecttitle   VARCHAR(50),
           weekEndingDate DATE,
		   workState      Varchar(10),
		   workCountry    Varchar(15),
		   checkStatus    Varchar(1),
		   checkEffectiveDate DATE,
		   fileRefId      Varchar(200),
		   IsCheckDD      Char(1)
        );

            INSERT INTO #tmp_results
			(paysheetid    ,
			 checknumber   ,
             paydate       ,
             workEndDate   ,
             checkamount   ,
             checkgross    ,
             projecttitle  ,
             weekEndingDate,
			 workState     ,
			 workCountry   ,
			 checkStatus   ,
			 checkEffectiveDate,
			 fileRefId,
			 IsCheckDD)

            SELECT     DISTINCT ps.pay_sheet_id,
			           ps.check_number AS checkNumber,
			           ps.pay_date AS payDate,
                       CONVERT(DATE, NULL) AS workEndDate,
					   ps.net_amount AS checkAmount,
					   0.00 AS checkGross,
					   proj.proj_name AS projectTitle,
					   CONVERT(DATE, NULL) AS weekEndingDate,
					   CONVERT(VARCHAR(10), NULL) AS workState,
					   CONVERT(VARCHAR(10), NULL) AS workCountry,
					   iif (pp.payment_status IS NULL , '', pp.payment_status) as checkStatus,
					   ps.ECAD as checkEffectiveDate,
					   ps.file_reference_id,
					   IIF(pp.Payment_Type='D','Y',(CASE WHEN EXISTS(SELECT 1 FROM CapsPay.Ps_Payment cpp WHERE pp.Check_Number=cpp.Check_Number
					   AND ISNULL(cpp.Payment_Type,'')='D' AND cpp.Is_Deleted=0 AND ISNULL(cpp.Amount,0)>0
					   AND ISNULL(cpp.Payment_Status,'')!='V') THEN 'Y' ELSE 'N' END)) AS IsCheckDD
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps WITH (INDEX (IX_Ps_Pay_Sheet_Ssn_Is_Deleted)) ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
			INNER JOIN CapsPay.Pr_Invoice inv on inv.Invoice_Group_Id = ig.Invoice_Group_Id and inv.is_deleted=0
			INNER JOIN CapsPay.Pa_Batch pb on pb.Invoice_Id = inv.Invoice_Id and pb.is_deleted=0
			LEFT JOIN CapsPay.Ps_Pay_Sheet ops ON ops.Pay_Sheet_Reprint_Id = ps.Pay_Sheet_Id AND ops.Is_Deleted=0
            WHERE       ig.Is_Sent_To_Accounting = 1
                       AND ps.is_deleted = 0
					   AND ops.Pay_Sheet_Id IS NULL
					   AND ISNULL(pp.payment_status,'')!='V'
                       AND ig.is_deleted = 0
                       AND pp.is_deleted = 0
					   AND ps.Check_Number IS NOT NULL
					   AND ps.Ssn=@V_SSN
					   AND (@V_Start_Date IS NULL OR ps.Pay_Date BETWEEN @V_Start_Date AND @V_End_Date)
					   AND
					   (CASE WHEN ps.Is_Do_Not_Display_Checks=1 THEN 0 
					        WHEN pb.Batch_Type='Adjustment' AND ps.Net_Amount=0 THEN 0 ELSE 1 END) =1
					   ORDER BY payDate DESC


		CREATE CLUSTERED INDEX IX_tempPaysheetId ON #tmp_results ([paysheetid]);

		Create table #tmp_gross_details
		(paysheetid INT,
		 work_start_date date,
		 work_end_date date,
		 pay_amount decimal(20,6),
		 workState Varchar(10),
		 workCountry Varchar(15),
		 recordType Varchar(1))

			  Insert Into #tmp_gross_details
			  (paysheetid,
			   work_start_date,
			   work_end_date,
			   pay_amount,
			   workState,
			   workCountry,
			   recordType)
			  SELECT     tch.Pay_Sheet_Id,
			             tcg.Work_Start_Date,
						 tcg.Work_End_Date,
						 tcg.G_Gross,
						 tcg.Work_State,
						 loc.country,
						 'G'
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              JOIN		 CapsPay.Su_Location loc on loc.location_id=tcg.location_id;

			  Insert Into #tmp_gross_details
			  (paysheetid,
			   work_start_date,
			   work_end_date,
			   pay_amount,
			   workState,
			   workCountry,
			   recordType)
			  SELECT     tch.Pay_Sheet_Id,
			             tce.expense_date,
						 tce.expense_date,
						 tce.Expense_Amount,
						 tce.Work_State,
						 loc.country,
						 'E'
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.vw_tc_expense tce (NOLOCK) ON tch.timecard_header_id = tce.timecard_header_id
                                                            AND tce.is_deleted = 0
              JOIN		 CapsPay.Su_Location loc on loc.location_id=tce.location_id
			  WHERE      isnull(tch.timecard_type_id, 0) != 5;

			  Insert Into #tmp_gross_details
			  (paysheetid,
			   work_start_date,
			   work_end_date,
			   pay_amount,
			   workState,
			   workCountry,
			   recordType)
              SELECT     tch.pay_sheet_id,
			             tco.Other_Pay_Date,
						 tco.Other_Pay_Date,
						 tco.Other_Pay_Total_Gross,
						 tco.Work_State,
						 loc.country,
						 'O'
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.vw_Tc_Other_Pay tco (NOLOCK) ON tch.timecard_header_id = tco.timecard_header_id
                                                              AND tco.is_deleted = 0
              JOIN		 CapsPay.Su_Location loc on loc.location_id=tch.location_id
			  WHERE      isnull(tch.timecard_type_id, 0) != 5;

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
			SET weekEndingDate=paydate
			WHERE weekEndingDate IS NULL;

		    UPDATE Res
		    SET    res.checkgross = gross.pay_amount
		    FROM   #tmp_results res
			    	 INNER JOIN (Select tcg.paysheetid,sum(tcg.pay_amount) as pay_amount
			    	 From #tmp_gross_details tcg 
			    	 Group By tcg.paysheetid
			    	 ) gross ON res.paysheetid = gross.paysheetid

		    UPDATE Res
		    SET    res.checkgross = gross.pay_amount
		    FROM   #tmp_results res
			    	 INNER JOIN (Select tcg.paysheetid,sum(tcg.pay_amount) as pay_amount
			    	 From #tmp_gross_details tcg 
			    	 Group By tcg.paysheetid
			    	 ) gross ON res.paysheetid = gross.paysheetid

		    UPDATE Res
		    SET    res.workState = IIF(wsCount.workStateCount>1,'Multiple',tcg.workState),
			       res.workCountry = IIF(wcCount.workCountryCount>1,'Multiple',tcg.workCountry)
		    FROM   #tmp_results res
			    	 INNER JOIN (Select tcg.paysheetid,count(distinct workState) as workStateCount
			    	 From #tmp_gross_details tcg 
			    	 Group By tcg.paysheetid
			    	 ) wsCount ON res.paysheetid = wsCount.paysheetid
					 INNER JOIN (Select tcg.paysheetid,count(distinct workCountry) as workCountryCount
			    	 From #tmp_gross_details tcg 
			    	 Group By tcg.paysheetid
			    	 ) wcCount ON res.paysheetid = wcCount.paysheetid
					INNER JOIN #tmp_gross_details tcg on tcg.paysheetid=res.paysheetid
					and wscount.paysheetid=tcg.paysheetid
	  
      SELECT checknumber,
	         paydate,
			 checkamount,
			 checkgross,
			 projecttitle,
			 weekEndingDate,
			 workState,
			 workCountry,
			 checkStatus,
			 checkEffectiveDate,
			 fileRefId,
			 IsCheckDD
      FROM   #tmp_results
	  ORDER BY paydate DESC

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details;
  END;