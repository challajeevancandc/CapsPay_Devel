SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Original Author	  : Sampath Kumar
-- Original Create date: 12/01/2020
-- Description: Email the pending Direct Deposits list.
-- Parameters : N/A
-- Change History:
--  Version	Date_Created	Created_By			Deatils
--	1.0		12/01/2020		Sampath Kumar		Created initial version
--	2.0		02/09/2022		Mahender Muske		#tkt--https://castandcrew.assembla.com/spaces/capspay-new/tickets/12885-dd-job---schedules-and-alerts/details
-- =============================================

CREATE PROCEDURE [CapsPay].[usp_pending_dd_info]
AS

BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @body NVARCHAR(MAX);
DECLARE @tableHTML VARCHAR(5);
DECLARE	@TableHead NVARCHAR(1000);
DECLARE	@TableTail NVARCHAR(1000);
DECLARE @Hour INT = DATEPART(HOUR,GETDATE());
DECLARE @Minutes INT = DATEPART(MINUTE,GETDATE());
DECLARE @PendingDDs TABLE(Check_Number BIGINT,Pay_Date DATE);
DECLARE @recipients VARCHAR(100) = CASE WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_Dev_Redesign' OR DB_NAME(DB_ID()) ='Caps_Pay_Payroll_Test' THEN 'capspayprojectdevteam@capspayroll.com'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_UAT' OR DB_NAME(DB_ID()) ='Caps_Pay_Payroll_STAGE' THEN 'capspayprojectdevteam@capspayroll.com;SystemTesters@capspayroll.com'
										ELSE 'DPerera@capspayroll.com;systemsupport@capspayroll.com;AppSupport@capspayroll.com;svilasagaram@capspayroll.com' END ;
DECLARE @environment VARCHAR(10) = CASE WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_Dev_Redesign' THEN 'DEV'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_Test' THEN 'TEST'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_UAT' THEN 'UAT'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_STAGE' THEN 'STAGE'
										ELSE '' END ; 
DECLARE @subject VARCHAR(100) = CASE WHEN ISNULL(@environment,'')!='' THEN concat(@environment+ ' : Pending DD Info ', CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt')))
									ELSE concat('Pending DD Info ', CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt'))) END ;

IF (@Hour IN (10,16,18,19,20) AND @Minutes >= 30) 
BEGIN
INSERT INTO @PendingDDs
        ( Check_Number, Pay_Date )
		
SELECT pp.Check_Number,
       ig.Pay_Date
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Payment pp
        ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND pp.Is_Deleted = 0
    LEFT JOIN CapsPay.Ps_Payment ppv
        ON ppv.Ps_Payment_Void_From_Id = pp.Ps_Payment_Id
           AND ppv.Is_Deleted = 0
    LEFT JOIN CapsPay.Ps_Pay_Sheet psv
        ON psv.Pay_Sheet_Id = ppv.Pay_Sheet_Id
           AND psv.Is_Deleted = 0
           AND psv.Pay_Date = ps.Pay_Date
    LEFT JOIN CapsPay.Pr_Invoice_Group igv
        ON psv.Invoice_Group_Id = igv.Invoice_Group_Id
           AND igv.Is_Deleted = 0
           AND igv.Is_Sent_To_Accounting = 1
WHERE ig.Is_Sent_To_Accounting = 1
      AND ig.Is_Deleted = 0
      AND igv.Invoice_Group_Id IS NULL
      AND ISNULL(pp.Amount, 0) != 0
      AND pp.Is_Sent_To_Bank = 0
      AND pp.Cleared_Datetime IS NULL
      AND pp.Check_Number IS NOT NULL
      AND pp.Payment_Type = 'D'
	  /*tkt#12855 Look back time is reduced by 2 minutes to reduce the false alarms */
	  AND ig.Hold_Release_On<DATEADD(mi,-2,DATETIME2FROMPARTS(YEAR(GETDATE()),MONTH(GETDATE()),DAY(GETDATE()),DATEPART(HOUR,GETDATE()),0,0,0,0)) 
      AND ps.Pay_Date >= CONVERT(DATE, GETDATE() - 14)
GROUP BY pp.Check_Number,
         ig.Pay_Date
HAVING SUM(pp.Amount) > 0;
SET @TableTail = '</table><br>Thank You <br> Your CAPS Team</body></html>' ;
SET @TableHead = '<html><head>' + '<style>'
    + 'td {border: solid black;border-width: 1px;padding-left:35px;padding-right:35px;padding-top:1px;padding-bottom:1px;font: 11px arial} '
    + '</style>' + '</head>' + '<body>' + 'Hi,
	<br><br>
    This is to notify that below check numbers are pending in '+ FORMAT(GETDATE(),'hh:00 tt')+' direct deposit schedule.'
    + ' <br><br> <table cellpadding=0 cellspacing=0 border=0>' 
    + '<tr> <td bgcolor=#E6E6FA><b>Check_Number</b></td>'
    + '<td bgcolor=#E6E6FA><b>Pay_Date</b></td>';

SET @Body = ( SELECT    td = CONVERT(VARCHAR(10), Check_Number,20), '',
                        td = Pay_Date, ''
			  FROM @PendingDDs
            FOR   XML RAW('tr'),
                  ELEMENTS
            )

SELECT  @Body = @TableHead + ISNULL(@Body, '') + @TableTail


IF EXISTS( SELECT 1 FROM @PendingDDs)
BEGIN

EXEC msdb.dbo.sp_send_dbmail 
@profile_name = 'CapsPay Dev DB Notifications',
@recipients = @recipients,
@subject = @subject,
@body = @Body,
@body_format = 'HTML' ;

END;
END;

END
GO


