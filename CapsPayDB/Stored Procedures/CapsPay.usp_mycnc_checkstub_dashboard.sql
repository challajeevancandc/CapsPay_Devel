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
          Return;
      END;

      SET @V_End_Date = ISNULL(@V_End_Date,@V_Start_Date);
      
      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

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
      IF OBJECT_ID('tempdb..#tworking_pp') IS NOT NULL
        DROP TABLE #tworking_pp;
        
      CREATE TABLE #tworking_pp
      (
          paysheetid INT PRIMARY KEY,
          reportid INT,
          pay_period_start DATE,
          pay_period_end DATE
      );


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


      INSERT INTO #tworking_pp (paysheetid, reportid, pay_period_start, pay_period_end)
      SELECT res.paysheetid, 
             res.reportid,
             ISNULL(MIN(gd.work_start_date), res.paydate) AS pay_period_start,
             ISNULL(MAX(gd.work_end_date), res.paydate) AS pay_period_end
      FROM #tmp_results res
      LEFT JOIN #tmp_gross_details gd ON res.paysheetid = gd.paysheetid
      GROUP BY res.paysheetid, res.reportid, res.paydate;


      -- Process each paysheet based on its reportid
      DECLARE @process_paysheetid INT, @process_reportid INT, @pay_period_end DATE, @weekEndingDate DATE

      -- Define a cursor to process each record
      DECLARE report_cursor CURSOR FOR 
          SELECT paysheetid, reportid, pay_period_end 
          FROM #tworking_pp
          ORDER BY paysheetid;

      OPEN report_cursor;
      FETCH NEXT FROM report_cursor INTO @process_paysheetid, @process_reportid, @pay_period_end;

      WHILE @@FETCH_STATUS = 0
      BEGIN

          SET @weekEndingDate = NULL;

          -- Map report ID to the corresponding logic
          IF @process_reportid = 1054  -- @P_Report_Id = 1 - Payroll Check Generic - Static Pay Period
          BEGIN
              -- Sunday to Saturday pay period
              SET @weekEndingDate = DATEADD(DAY, 7 - DATEPART(WEEKDAY, @pay_period_end), @pay_period_end);
          END
          ELSE IF @process_reportid = 1078  -- @P_Report_Id = 2 - Payroll Check Generic - Semi-monthly
          BEGIN
              -- Semi-monthly (1-15 or 16-EOM)
              IF DATEPART(DAY, @pay_period_end) <= 15 
                  SET @weekEndingDate = DATEADD(DAY, 15 - DATEPART(DAY, @pay_period_end), @pay_period_end);
              ELSE
                  SET @weekEndingDate = EOMONTH(@pay_period_end);
          END
          ELSE IF @process_reportid = 1086  -- @P_Report_Id = 3 - Payroll Check Generic - Biweekly (Sun-sat)
          BEGIN
              -- Use the biweekly schedule starting from 12/26/2021
              DECLARE @biweek_start DATE = '12/26/2021';
              DECLARE @current_date DATE = @biweek_start;
              
              WHILE @current_date <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date AND DATEADD(DAY, 13, @current_date)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 13, @current_date);
                      BREAK;
                  END
                  SET @current_date = DATEADD(DAY, 14, @current_date);
              END
          END
          ELSE IF @process_reportid = 1080  -- @P_Report_Id = 4 - Payroll Check Generic - Weekly (Mon-Sun)
          BEGIN
              -- Monday to Sunday pay period
              DECLARE @dayOfWeek INT = DATEPART(WEEKDAY, @pay_period_end);
              IF @dayOfWeek = 1 -- Sunday
                  SET @weekEndingDate = @pay_period_end;
              ELSE
                  SET @weekEndingDate = DATEADD(DAY, 8 - @dayOfWeek, @pay_period_end);
          END
          ELSE IF @process_reportid = 1079  -- @P_Report_Id = 5 - Payroll Check Generic - Biweekly (Sun-sat)
          BEGIN
              -- Use the biweekly schedule starting from 01/01/2023
              DECLARE @biweek_start5 DATE = '01/01/2023';
              DECLARE @current_date5 DATE = @biweek_start5;
              
              WHILE @current_date5 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date5 AND DATEADD(DAY, 13, @current_date5)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 13, @current_date5);
                      BREAK;
                  END
                  SET @current_date5 = DATEADD(DAY, 14, @current_date5);
              END
          END
          ELSE IF @process_reportid = 1097  -- @P_Report_Id = 6 - Payroll Check Generic - Biweekly (Sat-Fri)
          BEGIN
              -- Use the biweekly schedule starting from 12/31/2022
              DECLARE @biweek_start6 DATE = '12/31/2022';
              DECLARE @current_date6 DATE = @biweek_start6;
              
              WHILE @current_date6 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date6 AND DATEADD(DAY, 13, @current_date6)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 13, @current_date6);
                      BREAK;
                  END
                  SET @current_date6 = DATEADD(DAY, 14, @current_date6);
              END
          END
          ELSE IF @process_reportid = 1099  -- @P_Report_Id = 7 - Payroll Check Generic - Biweekly (Thu-wed)
          BEGIN
              -- Use the biweekly schedule starting from 2022-12-22
              DECLARE @biweek_start7 DATE = '2022-12-22';
              DECLARE @current_date7 DATE = @biweek_start7;
              
              WHILE @current_date7 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date7 AND DATEADD(DAY, 13, @current_date7)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 13, @current_date7);
                      BREAK;
                  END
                  SET @current_date7 = DATEADD(DAY, 14, @current_date7);
              END
          END
          ELSE IF @process_reportid = 1100  -- @P_Report_Id = 8 - Payroll Check Generic - Biweekly (Mon-Sun)
          BEGIN
              -- Use the biweekly schedule starting from 12/19/2022
              DECLARE @biweek_start8 DATE = '12/19/2022';
              DECLARE @current_date8 DATE = @biweek_start8;
              
              WHILE @current_date8 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date8 AND DATEADD(DAY, 13, @current_date8)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 13, @current_date8);
                      BREAK;
                  END
                  SET @current_date8 = DATEADD(DAY, 14, @current_date8);
              END
          END
          ELSE IF @process_reportid = 1098  -- @P_Report_Id = 9 - Payroll Check Generic - weekly (Thu-wed)
          BEGIN
              -- Use the weekly schedule starting from 2022-12-22
              DECLARE @week_start9 DATE = '2022-12-22';
              DECLARE @current_date9 DATE = @week_start9;
              
              WHILE @current_date9 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date9 AND DATEADD(DAY, 6, @current_date9)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 6, @current_date9);
                      BREAK;
                  END
                  SET @current_date9 = DATEADD(DAY, 7, @current_date9);
              END
          END
          ELSE IF @process_reportid = 1101  -- @P_Report_Id = 10 - Payroll Check Generic - Biweekly (Mon-Sun-12/26/2022)
          BEGIN
              -- Use the biweekly schedule starting from 12/26/2022
              DECLARE @biweek_start10 DATE = '12/26/2022';
              DECLARE @current_date10 DATE = @biweek_start10;
              
              WHILE @current_date10 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date10 AND DATEADD(DAY, 13, @current_date10)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 13, @current_date10);
                      BREAK;
                  END
                  SET @current_date10 = DATEADD(DAY, 14, @current_date10);
              END
          END
          ELSE IF @process_reportid = 1104  -- @P_Report_Id = 11 - Payroll Check Generic - weekly (Sat-Fri)
          BEGIN
              -- Use the weekly schedule starting from 12/31/2022
              DECLARE @week_start11 DATE = '12/31/2022';
              DECLARE @current_date11 DATE = @week_start11;
              
              WHILE @current_date11 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date11 AND DATEADD(DAY, 6, @current_date11)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 6, @current_date11);
                      BREAK;
                  END
                  SET @current_date11 = DATEADD(DAY, 7, @current_date11);
              END
          END
          ELSE IF @process_reportid = 1122  -- @P_Report_Id = 13 - Payroll Check Generic - Weekly (Tues-Mon)
          BEGIN
              -- Use the weekly schedule starting from 01/02/2024
              DECLARE @week_start13 DATE = '01/02/2024';
              DECLARE @current_date13 DATE = @week_start13;
              
              WHILE @current_date13 <= @pay_period_end
              BEGIN
                  IF @pay_period_end BETWEEN @current_date13 AND DATEADD(DAY, 6, @current_date13)
                  BEGIN
                      SET @weekEndingDate = DATEADD(DAY, 6, @current_date13);
                      BREAK;
                  END
                  SET @current_date13 = DATEADD(DAY, 7, @current_date13);
              END
          END
          
          -- If weekEndingDate is  NULL, use paydate 
          IF @weekEndingDate IS NULL
          BEGIN
              -- Get paydate for this paysheet
              SELECT @weekEndingDate = paydate
              FROM #tmp_results
              WHERE paysheetid = @process_paysheetid;
          END
          
          -- Update the weekEndingDate in the results table
          UPDATE #tmp_results
          SET weekEndingDate = @weekEndingDate
          WHERE paysheetid = @process_paysheetid;
          
          FETCH NEXT FROM report_cursor INTO @process_paysheetid, @process_reportid, @pay_period_end;
      END

      CLOSE report_cursor;
      DEALLOCATE report_cursor;


      UPDATE Res
      SET    res.checkgross = ISNULL(gross.pay_amount, 0)
      FROM   #tmp_results res
             INNER JOIN (Select tcg.paysheetid, sum(tcg.pay_amount) as pay_amount
                       From #tmp_gross_details tcg 
                       Group By tcg.paysheetid
                       ) gross ON res.paysheetid = gross.paysheetid;


      UPDATE Res
      SET    res.workState = IIF(wsCount.workStateCount>1, 'Multiple', tcg.workState),
             res.workCountry = IIF(wcCount.workCountryCount>1, 'Multiple', tcg.workCountry)
      FROM   #tmp_results res
             INNER JOIN (Select tcg.paysheetid, count(distinct workState) as workStateCount
                        From #tmp_gross_details tcg 
                        Group By tcg.paysheetid
                        ) wsCount ON res.paysheetid = wsCount.paysheetid
             INNER JOIN (Select tcg.paysheetid, count(distinct workCountry) as workCountryCount
                        From #tmp_gross_details tcg 
                        Group By tcg.paysheetid
                        ) wcCount ON res.paysheetid = wcCount.paysheetid
             INNER JOIN #tmp_gross_details tcg on tcg.paysheetid = res.paysheetid
             and wscount.paysheetid = tcg.paysheetid;
  
      -- Return the final result set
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
      ORDER BY paydate DESC;

      -- Clean up temporary tables
      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details;
        
      IF OBJECT_ID('tempdb..#tworking_pp') IS NOT NULL
        DROP TABLE #tworking_pp;
  END;