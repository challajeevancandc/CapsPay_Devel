

DECLARE @body NVARCHAR(MAX);
DECLARE @tableHTML VARCHAR(5);
DECLARE	@TableHead NVARCHAR(1000);
DECLARE	@TableTail NVARCHAR(1000);
DECLARE @Batches TABLE(Batch_ID BIGINT,Check_Number BIGINT);
DECLARE @recipients VARCHAR(100) = CASE WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_Dev_Redesign' OR DB_NAME(DB_ID()) ='Caps_Pay_Payroll_Test' THEN 'mahender.muske@castandcrew.com.com'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_UAT' OR DB_NAME(DB_ID()) ='Caps_Pay_Payroll_STAGE' THEN 'mahender.muske@castandcrew.com.com'
										ELSE 'mahender.muske@castandcrew.com;Dwayne.Bilka@castandcrew.com;billc@mediaservices.com; sasealu@capspayroll.com;systemsupport@capspayroll.com' END ;
DECLARE @environment VARCHAR(10) = CASE WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_Dev_Redesign' THEN 'DEV'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_Test' THEN 'TEST'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_UAT' THEN 'UAT'
										WHEN  DB_NAME(DB_ID()) = 'Caps_Pay_Payroll_STAGE' THEN 'STAGE'
										ELSE '' END ; 
DECLARE @subject VARCHAR(100) = CASE WHEN ISNULL(@environment,'')!='' THEN concat(@environment+ ' : Checks Cleared Datime as of ', CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt')))
									ELSE concat('Checks Cleared Datime as of ', CONVERT(varchar(50), FORMAT (getdate(), 'MM/dd/yyyy hh:mm:ss tt'))) END ;


INSERT INTO @Batches
        ( Batch_ID, Check_Number)
		
SELECT DISTINCT tch.batch_id,pmt.check_number 
FROM CapsPay.Ps_Pay_Sheet ps (NOLOCK)
JOIN CapsPay.Ps_Payment pmt  (NOLOCK) ON pmt.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pmt.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig  (NOLOCK) ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch  (NOLOCK) ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
WHERE  ps.Pay_Year = YEAR(getdate())
AND CAST(Pmt.cleared_datetime AS DATE) < ps.pay_date
AND pmt.amount>0
and ig.Is_Sent_To_Accounting=0


SET @TableTail = '</table><br>Thank You <br> Your CAPS Team</body></html>' ;
SET @TableHead = '<html><head>' + '<style>'
    + 'td {border: solid black;border-width: 1px;padding-left:35px;padding-right:35px;padding-top:1px;padding-bottom:1px;font: 11px arial} '
    + '</style>' + '</head>' + '<body>' + 'Hi,
	<br><br>
    This is to notify that below batches with check numbers have a prior cleared_datetime.'
    + ' <br><br> <table cellpadding=0 cellspacing=0 border=0>' 
    + '<tr> <td bgcolor=#E6E6FA><b>Check_Number</b></td>'
    + '<td bgcolor=#E6E6FA><b>Pay_Date</b></td>';

SET @Body = ( SELECT    td = CONVERT(VARCHAR(10), Check_Number,20), '',
                        td = Batch_ID, ''
			  FROM @Batches
            FOR   XML RAW('tr'),
                  ELEMENTS
            )

SELECT  @Body = @TableHead + ISNULL(@Body, '') + @TableTail


IF EXISTS( SELECT 1 FROM @Batches)
BEGIN

EXEC msdb.dbo.sp_send_dbmail 
@profile_name = 'CapsPay Dev DB Notifications',
@recipients = @recipients,
@subject = @subject,
@body = @Body,
@body_format = 'HTML' ;

END;