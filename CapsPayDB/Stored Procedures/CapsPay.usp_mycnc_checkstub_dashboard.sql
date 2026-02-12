SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_mycnc_checkstub_dashboard] @P_SSN VARCHAR(9), @P_START_Date DATE, @P_End_Date DATE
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
  RETURN;
  END;
  
  SET @V_End_Date = ISNULL(@V_End_Date,@V_Start_Date);
  
  DROP TABLE IF EXISTS #tmp_results;
  
  CREATE TABLE #tmp_results
  (  paysheetid     INT,
  reportid       INT,
  checknumber    BIGINT,
  paydate        DATE,
  workEndDate    DATE,
  checkamount    DECIMAL(18, 2),
  checkgross     DECIMAL(20, 6),
  projecttitle   VARCHAR(50),
  weekEndingDate DATE,
  payPeriodStartDate DATE,
  payPeriodEndDate   DATE,
  workState      Varchar(10),
  workCountry    Varchar(15),
  checkStatus    Varchar(1),
  checkEffectiveDate DATE,
  fileRefId      Varchar(200),
  IsCheckDD      Char(1)
  );
  
  INSERT INTO #tmp_results
  (paysheetid    ,
  reportid      ,
  checknumber   ,
  paydate       ,
  workEndDate   ,
  checkamount   ,
  checkgross    ,
  projecttitle  ,
  weekEndingDate,
  payPeriodStartDate,
  payPeriodEndDate,	
  workState     ,
  workCountry   ,
  checkStatus   ,
  checkEffectiveDate,
  fileRefId,
  IsCheckDD)
  
  SELECT     DISTINCT ps.pay_sheet_id,
  ps.Report_Id,
  ps.check_number AS checkNumber,
  ps.pay_date AS payDate,
  CONVERT(DATE, NULL) AS workEndDate,
  ps.net_amount AS checkAmount,
  0.00 AS checkGross,
  proj.proj_name AS projectTitle,
  CONVERT(DATE, NULL) AS weekEndingDate,
  ISNULL(ps.Pay_Period_Start_Date, CONVERT(DATE, NULL)) AS payPeriodStartDate,
   ISNULL(ps.Pay_Period_End_Date, CONVERT(DATE, NULL))   AS payPeriodEndDate,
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
  ORDER BY payDate DESC;
  
  CREATE CLUSTERED INDEX IX_tempPaysheetId ON #tmp_results ([paysheetid]);
  
  
  -- Create a temporary table to store work dates
  
  
  DROP TABLE IF EXISTS #tmp_gross_details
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
  JOIN       CapsPay.Su_Location loc on loc.location_id=tcg.location_id;
  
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
  JOIN       CapsPay.Su_Location loc on loc.location_id=tce.location_id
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
  JOIN       CapsPay.Su_Location loc on loc.location_id=tch.location_id
  WHERE      isnull(tch.timecard_type_id, 0) != 5;
  
  CREATE CLUSTERED INDEX IX_#tmp_gross_details_PaysheetId ON #tmp_gross_details (paysheetid);
  
  -- Create and populate pay period dates from helper SP
       
            DROP TABLE IF EXISTS #pay_periods_from_helper;
        CREATE TABLE #pay_periods_from_helper
            (
                Pay_Sheet_Id     BIGINT,								 
                pay_period_start DATE,					 
                pay_period_end   DATE
            );
																  
        DECLARE
            @paysheetid     BIGINT,
            @invoicegroupid BIGINT,
            @reportid       INT;
									 																		 
        DECLARE payperiod_cursor CURSOR FOR
            SELECT  DISTINCT
                    ps.Pay_Sheet_Id,
                    ps.Invoice_Group_Id,
                    ps.Report_Id
            FROM
                    #tmp_results         tmp
                JOIN
                    CapsPay.Ps_Pay_Sheet ps
                        ON ps.Pay_Sheet_Id = tmp.paysheetid
                           AND ps.Is_Deleted = 0
            WHERE
                    ps.Pay_Period_Start_Date IS NULL
                    AND ps.Pay_Period_End_Date IS NULL;
        OPEN payperiod_cursor;
        FETCH NEXT FROM payperiod_cursor
        INTO
            @paysheetid,
            @invoicegroupid,
            @reportid;

        WHILE @@FETCH_STATUS = 0
            BEGIN
                INSERT INTO #pay_periods_from_helper
                EXEC [CapsPay].[usp_update_check_report_ids_in_pay_sheet]
                    @P_Invoice_Group_Id = @invoicegroupid,
                    @P_Report_Id = @reportid,
                    @P_Report_Group_Id = NULL,
                    @P_Pay_Sheet_Id = @paysheetid,
                    @P_Output = 1
 --                   WITH RECOMPILE						 

                FETCH NEXT FROM payperiod_cursor
                INTO
                    @paysheetid,
                    @invoicegroupid,
                    @reportid;
            END;

        CLOSE payperiod_cursor;
        DEALLOCATE payperiod_cursor;
			  
       update tmp
        SET
                payPeriodStartDate = helper.pay_period_start,
                payPeriodEndDate = helper.pay_period_end
        FROM
                #tmp_results             tmp
            JOIN
                #pay_periods_from_helper helper
                    ON tmp.paysheetid = helper.Pay_Sheet_Id;
  
  UPDATE Res
  SET    res.checkgross = ISNULL(gross.pay_amount, 0)
  FROM   #tmp_results res
  INNER JOIN (SELECT tcg.paysheetid, SUM(tcg.pay_amount) AS pay_amount
  FROM #tmp_gross_details tcg
  GROUP BY tcg.paysheetid
  ) gross ON res.paysheetid = gross.paysheetid;
  
  
  UPDATE Res
  SET    res.workState = IIF(wsCount.workStateCount>1, 'Multiple', tcg.workState),
  res.workCountry = IIF(wcCount.workCountryCount>1, 'Multiple', tcg.workCountry)
  FROM   #tmp_results res
  INNER JOIN (SELECT tcg.paysheetid, COUNT(DISTINCT workState) AS workStateCount
  FROM #tmp_gross_details tcg
  GROUP BY tcg.paysheetid
  ) wsCount ON res.paysheetid = wsCount.paysheetid
  INNER JOIN (SELECT tcg.paysheetid, COUNT(DISTINCT workCountry) AS workCountryCount
  FROM #tmp_gross_details tcg
  GROUP BY tcg.paysheetid
  ) wcCount ON res.paysheetid = wcCount.paysheetid
  INNER JOIN #tmp_gross_details tcg ON tcg.paysheetid = res.paysheetid
  AND wscount.paysheetid = tcg.paysheetid;
  
  -- Return the final result set
  SELECT checknumber,
  paydate,
  checkamount,
  checkgross,
  projecttitle,
  NULL AS weekEndingDate,
  payPeriodStartDate AS 'payStartDate',
  payPeriodEndDate AS 'payEndDate',
  workState,
  workCountry,
  checkStatus,
  checkEffectiveDate,
  fileRefId,
  IsCheckDD
  FROM   #tmp_results
  ORDER BY paydate DESC;
  
  -- Clean up temporary tables

  DROP TABLE IF EXISTS #tmp_results;
  
  DROP TABLE IF EXISTS #tmp_gross_details;
 
  END;
  
GO


