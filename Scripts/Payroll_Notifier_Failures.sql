
/*
JobName: Prod-Support Monitoring 
StepName: Payroll Notifier Failures 
ScheduleAt: 9pm PST
*/

      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @body NVARCHAR(MAX);
DECLARE @tableHTML VARCHAR(5);
DECLARE	@TableHead NVARCHAR(1000);
DECLARE	@TableTail NVARCHAR(1000);
DECLARE @Hour INT = DATEPART(HOUR,GETDATE());
DECLARE @Minutes INT = DATEPART(MINUTE,GETDATE());
DECLARE @PendingPayrollNotification TABLE(Msg VARCHAR(MAX),Created_On DATETIME);
DECLARE @recipients VARCHAR(100) = 'capspayone.tech@CastandCrew.com;Capspay.tech@CastandCrew.com';
DECLARE @environment VARCHAR(10) = 'PROD';
										
DECLARE @subject VARCHAR(100) = CASE WHEN ISNULL(@environment,'')!='' THEN concat(@environment+ ' : Pending Payroll Notifications ', CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt')))
									ELSE concat('Pending Payroll Notifications ', CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt'))) END ;
/*
IF (@Hour IN (7) AND @Minutes >= 12)  
--(@Hour IN (10,16,18,19,20) AND @Minutes >= 30) 
BEGIN*/
INSERT INTO @PendingPayrollNotification
        ( Msg,Created_On)
		
Select REPLACE(Msg,'Exception Message : org.springframework.http.client.SimpleClientHttpRequestFactory:','') AS msg,Created_On
From capspay.API_Log with (nolock)
where step='PayrollModificationsNotifierImpl'
and msg like 'Exception Message%'
and created_on>=GETDATE()-1
Order by 1 desc


SET @TableTail = '</table><br>Thank You <br> Your CAPS Team</body></html>' ;
SET @TableHead = '<html><head>' + '<style>'
    + 'td {border: solid black;border-width: 1px;padding-left:35px;padding-right:35px;padding-top:1px;padding-bottom:1px;font: 11px arial} '
    + '</style>' + '</head>' + '<body>' + 'Hi,
	<br><br>
    This is to inform you that the following payroll notifications have failed due to the exceptions listed in the message column.<br> Please review the details below and take appropriate action.<br><br> Report executed on '+ CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt'))+'.'
    + '<br><br> <table cellpadding=0 cellspacing=0 border=0>' 
    + '<tr>  <td bgcolor=#E6E6FA><b>Msg</b></td>'
		 + '<td bgcolor=#E6E6FA><b>Created_On</b></td> </tr>';

SET @Body = ( SELECT    
			  td = CONVERT(VARCHAR(100), Msg,100), '',
			  td = Created_On, ''
			  FROM @PendingPayrollNotification
			     FOR   XML RAW('tr'),
					ELEMENTS
            )

SELECT  @Body = @TableHead + ISNULL(@Body, '') + @TableTail

IF EXISTS( SELECT 1 FROM @PendingPayrollNotification)
BEGIN

EXEC msdb.dbo.sp_send_dbmail 
@profile_name = 'CapsPay Dev DB Notifications',
@recipients = @recipients,
@subject = @subject,
@body = @Body,
@body_format = 'HTML' ;

END;