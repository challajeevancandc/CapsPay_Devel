CREATE PROCEDURE CapsPay.rp_ar_ach_debit_summary
AS
BEGIN
/* #2361: AR Automation to Oracle */
DECLARE @invoice_list TABLE (invoice_num BIGINT);
INSERT INTO @invoice_list (invoice_num) values (1000657689);
INSERT INTO @invoice_list (invoice_num) values (1000656451);
INSERT INTO @invoice_list (invoice_num) values (1000656926);
INSERT INTO @invoice_list (invoice_num) values (1000657027);
INSERT INTO @invoice_list (invoice_num) values (1000657060);
INSERT INTO @invoice_list (invoice_num) values (1000657359);

SELECT * FROM Capspay.Vw_invoice_summary where invoice_num IN (SELECT invoice_num FROM @invoice_list)

DECLARE @cc_prodco BIGINT, @cc_project BIGINT, @client_name VARCHAR(100), @proj_name VARCHAR(45), @invoice_num BIGINT, 
		@invoice_total DECIMAL(18, 2), @invoice_date DATETIME, @email VARCHAR(100), @production_company VARCHAR(100);
DECLARE @message_body VARCHAR(MAX) = '<body><table width="100%">', @invoice_line_out VARCHAR(MAX) = SPACE(0);

DECLARE C1 CURSOR FOR SELECT cc_prodco, cc_project, client_name, proj_name, invoice_num, invoice_total, invoice_date, email, production_company
from Capspay.Vw_invoice_summary where invoice_num IN (SELECT invoice_num FROM @invoice_list)
OPEN C1
FETCH NEXT FROM C1 INTO  @cc_prodco, @cc_project, @client_name, @proj_name, @invoice_num, @invoice_total, @invoice_date, @email, @production_company
WHILE @@FETCH_STATUS = 0
BEGIN
	SET @invoice_line_out = '';
	SET @invoice_line_out = CONCAT(@invoice_line_out, '<table><tr>', '<td>', 'Emailed To: ', ISNULL(@email, 'no email address found'), '</td>','</tr>');
	SET @invoice_line_out = CONCAT(@invoice_line_out, '<tr>', '<td>','The following invoices are being processed for Direct Debit on ', FORMAT(ISNULL(@invoice_date, GETDATE()), 'MM/dd/yyyy'), ':</td>','</tr></table>');
	SET @invoice_line_out = CONCAT(@invoice_line_out, '<table><strong><b><tr>', '<td align=right><u>Prod</u></td><td align=right><u>Proj</u></td><td align=left><u>Production Name</u></td><td align=left><u>Project Title</u></td><td align=right><u>Invoice #</u></td><td align=left><u>Invoice Date</u></td><td align=right><u>Invoice Total</u></td>', '</tr>');
	SET @invoice_line_out = CONCAT(@invoice_line_out, '<tr>', '<td align=right>', @cc_prodco ,'</td><td align=right>', @cc_project, '</td><td align=left>', @client_name, '</td><td align=left>', @proj_name ,'</td><td align=right>', @invoice_num, '</td><td align=left>', FORMAT(@invoice_date, 'MM/dd/yyyy'), '</td><td align=right>', FORMAT(@invoice_total, '#,##0.00'), '</td>', '</tr></b></strong></table>');
	SET @invoice_line_out = CONCAT(@invoice_line_out, '<table><tr><td></td></tr></table>');
	SET @message_body = CONCAT(@message_body, @invoice_line_out);
	FETCH NEXT FROM C1 INTO  @cc_prodco, @cc_project, @client_name, @proj_name, @invoice_num, @invoice_total, @invoice_date, @email, @production_company
END
CLOSE C1;
DEALLOCATE C1;
SET @message_body = CONCAT(@message_body, '</table></body>');

EXEC msdb.dbo.sp_send_dbmail
@recipients = N'dbilka@capspayroll.com;',
@copy_recipients = N'Lena.Kegham@castandcrew.com; PMaharatha@capspayroll.com; bpatil@capspayroll.com; Elina.Bekkerman@castandcrew.com; knham@capspayroll.com; Katarina.Obradovic@castandcrew.com;',
-- @copy_recipients = N'sasealu@capspayroll.com',
@subject = N'TEST (3rd TEST)- AR Summary Report - The following invoices are being processed for Direct Debit' ,
@body = @message_body,
@body_format = 'html';

END
