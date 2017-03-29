CREATE PROCEDURE CapsPay.rp_ar_invoice_summary
(
@invoice_date DATETIME,
@file_name VARCHAR(200)
)
AS
BEGIN
-- #2361: AR Automation to Oracle
-- #2552: Capspay AR Invoice to Oracle
-- EXECUTE msdb.dbo.sysmail_configure_sp 'MaxFileSize', '15000000';
-- doubling:  1000657984, 1000657546
-- select * from capspay.pr_invoice where invoice_num = 1000657984;
-- select * from capspay.pa_batch where invoice_id = 328806;
-- select * from capspay.pr_invoice_group where invoice_group_id = 321627;
-- select * from Capspay.Vw_invoice_summary where invoice_num = 1000657984
-- select * from Capspay.Vw_invoice_subtotal where invoice_num = 1000657984
-- trace
-- select * from Capspay.Cl_Client_Billing_Contact where client_id = 10194
-- exec CapsPay.rp_ar_invoice_summary '2017-02-23', 'ar_CAPS_170223_1703240953.csv'
SET Nocount ON;
SET TRANSACTION Isolation Level READ Uncommitted;

DECLARE @invoice_list TABLE (accountmate_db VARCHAR(45), invoice_num BIGINT, am_customer_num VARCHAR(15), invoice_type VARCHAR(20), invoice_date DATETIME, cc_prodco BIGINT, cc_project BIGINT, invoice_total DECIMAL(18, 2), invoice_count BIGINT, row_type VARCHAR(20), row_sort VARCHAR(20), comments1 VARCHAR(100), comments2 VARCHAR(100));
DECLARE @report_out TABLE (row_number BIGINT, eor_row_number BIGINT, accountmate_db VARCHAR(45), invoice_num BIGINT, am_customer_num VARCHAR(15), invoice_type VARCHAR(20), invoice_date DATETIME, cc_prodco BIGINT, cc_project BIGINT, invoice_total DECIMAL(18, 2), invoice_count BIGINT, row_type VARCHAR(20), row_sort VARCHAR(20), comments1 VARCHAR(100), comments2 VARCHAR(100));
DECLARE @message_body VARCHAR(MAX) = '';


IF OBJECT_ID('tempdb..##AR_Summary_Report') IS NOT NULL
	DROP TABLE ##AR_Summary_Report

IF OBJECT_ID('tempdb..##AR_Summary_Report_csv') IS NOT NULL
	DROP TABLE ##AR_Summary_Report_csv


INSERT INTO @invoice_list (accountmate_db, invoice_num, am_customer_num, invoice_type, invoice_date, cc_prodco, cc_project, row_type, row_sort) 
SELECT accountmate_db, invoice_num, MIN(am_customer_num) AS am_customer_num, 'INV' AS invoice_type, ig.pay_date, MIN(cc_prodco) AS cc_prodco, MIN(cc_project) AS cc_project, 'DETAIL', 'DDDDDDDDDD'
FROM capspay.pr_invoice_group ig
JOIN capspay.pr_invoice inv
ON ig.invoice_group_id = inv.invoice_group_id
AND ig.is_deleted = 0
AND inv.is_deleted = 0
JOIN capspay.pa_batch ba
	ON ba.invoice_id = inv.invoice_id
	AND ba.is_deleted = 0
	AND inv.is_deleted = 0
JOIN capspay.cl_project proj
	ON proj.project_id = ba.project_id
	AND proj.is_deleted = 0
JOIN capspay.cl_client cli
	ON proj.client_id = cli.client_id
	AND cli.is_deleted = 0
JOIN capspay.aa_eor eor
	ON eor.eor_id = ig.eor_id
	AND eor.is_deleted = 0
WHERE ig.is_sent_to_accounting = 1
AND ig.pay_date = @invoice_date
GROUP BY eor.accountmate_db, inv.invoice_num, ig.pay_date
ORDER BY accountmate_db, invoice_num, am_customer_num, cc_prodco, cc_project

DELETE FROM @invoice_list WHERE cc_prodco IS NULL or cc_project IS NULL;

-- SELECT list.*, summ.invoice_total
UPDATE list
SET list.invoice_total = summ.invoice_total,
invoice_type = CASE WHEN summ.invoice_total <= 0 THEN 'CM' ELSE 'INV' END
FROM @invoice_list list
JOIN Capspay.Vw_invoice_summary summ
ON summ.invoice_num = list.invoice_num

INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT accountmate_db, SUM(invoice_total) invoice_total, COUNT(*) AS invoice_count, 'GROUP_SUBTOTAL', 'SSSSSSSSSS'
FROM @invoice_list
WHERE row_type = 'DETAIL'
GROUP BY accountmate_db


--INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
--SELECT '', 0, 0, 'REPORT_HEADER', 'AAAHEADER4'

--INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
--SELECT '', 0, 0, 'REPORT_HEADER', 'AAAHEADER3'

INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort, comments1, comments2)
SELECT '', 0, 0, 'REPORT_HEADER_1', 'AAAHEADER1', 'Report_date', GETDATE()

INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort, comments1, comments2)
SELECT '', 0, 0, 'REPORT_HEADER_2', 'AAAHEADER2', 'File name', @file_name


INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT accountmate_db, 0, 0, 'REPORT_HEADER_3', 'BBBHEADER1'
FROM @invoice_list
WHERE LEN(RTRIM(ISNULL(accountmate_db, ''))) > 0
GROUP BY accountmate_db


INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT accountmate_db, 0, 0 AS invoice_count, 'GROUP_HEADER_3', 'CCCHEADER3'
FROM @invoice_list
WHERE LEN(RTRIM(ISNULL(accountmate_db, ''))) > 0
GROUP BY accountmate_db

INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT accountmate_db, 0, 0 AS invoice_count, 'GROUP_HEADER_2', 'CCCHEADER2'
FROM @invoice_list
WHERE LEN(RTRIM(ISNULL(accountmate_db, ''))) > 0
GROUP BY accountmate_db


INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT accountmate_db, 0, 0, 'GROUP_FOOTER_1', 'TTTTTTTTT1'
FROM @invoice_list
WHERE LEN(RTRIM(ISNULL(accountmate_db, ''))) > 0
GROUP BY accountmate_db

INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT accountmate_db, 0, 0, 'GROUP_FOOTER_2', 'TTTTTTTTT2'
FROM @invoice_list
WHERE LEN(RTRIM(ISNULL(accountmate_db, ''))) > 0
GROUP BY accountmate_db

INSERT INTO @invoice_list (accountmate_db, invoice_total, invoice_count, row_type, row_sort)
SELECT 'ZZZZZZZZZ8', SUM(invoice_total), COUNT(*), 'REPORT_TOTALS_2', 'ZZZZZZZZZ8'
FROM @invoice_list
WHERE LEN(RTRIM(ISNULL(accountmate_db, ''))) > 0
AND row_type = 'DETAIL';

INSERT INTO @report_out
(row_number, eor_row_number, accountmate_db, invoice_num, am_customer_num, invoice_type, invoice_date, cc_prodco, cc_project, invoice_total, invoice_count, row_type, row_sort, comments1, comments2)
SELECT ROW_NUMBER() OVER(ORDER BY accountmate_db, row_sort, row_type, am_customer_num, invoice_num) AS row_number, ROW_NUMBER() OVER(PARTITION BY accountmate_db ORDER BY accountmate_db, row_sort, row_type, am_customer_num, invoice_num) AS eor_row_number, 
accountmate_db, invoice_num, am_customer_num, invoice_type, invoice_date, cc_prodco, cc_project, invoice_total, invoice_count, row_type, row_sort, comments1, comments2
from @invoice_list




SELECT 
CASE 
	WHEN row_type = 'REPORT_HEADER_1' THEN  comments1 
	WHEN row_type = 'REPORT_HEADER_2' THEN comments1 
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN CONVERT(VARCHAR(20), invoice_num) 
	WHEN row_type = 'GROUP_HEADER_3' THEN 'invoice_num' 
	WHEN row_type = 'GROUP_HEADER_2' THEN 'accountmate_db' 
	WHEN row_type = 'GROUP_SUBTOTAL' THEN CONCAT('Total for ', accountmate_db, ':')
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_TOTALS_2' THEN  'Total for report'
END AS A, 
CASE 
	WHEN row_type = 'REPORT_HEADER_1' THEN comments2 
	WHEN row_type = 'REPORT_HEADER_2' THEN comments2 
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN am_customer_num 
	WHEN row_type = 'GROUP_HEADER_3' THEN 'am_customer_num'
	WHEN row_type = 'GROUP_HEADER_2' THEN accountmate_db 
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_SUBTOTAL' THEN SPACE(50)
	WHEN row_type = 'REPORT_TOTALS_2' THEN  SPACE(50)
END AS B,
CASE 
	WHEN row_type = 'REPORT_HEADER_1' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN invoice_type 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_3' THEN 'Type'
	WHEN row_type = 'GROUP_SUBTOTAL' THEN FORMAT(invoice_count, '###,###')
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_TOTALS_2' THEN FORMAT(invoice_count, '###,###')
END AS C,
CASE 
	WHEN row_type = 'REPORT_HEADER_1' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN FORMAT(invoice_date, 'MM/dd/yyyy') 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_3' THEN 'Invoice Date'
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_SUBTOTAL' THEN SPACE(50)
	WHEN row_type = 'REPORT_TOTALS_2' THEN  SPACE(50)
END AS D,
CASE 
	WHEN row_type = 'REPORT_HEADER_1' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN CONVERT(VARCHAR(20), cc_prodco) 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_3' THEN 'CC_ProdCo'
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_SUBTOTAL' THEN SPACE(50)
	WHEN row_type = 'REPORT_TOTALS_2' THEN  SPACE(50)
END AS E,
CASE
	WHEN row_type = 'REPORT_HEADER_1' THEN  SPACE(50) 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN CONVERT(VARCHAR(20), cc_project) 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_3' THEN 'CC_Project'
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_SUBTOTAL' THEN SPACE(50)
	WHEN row_type = 'REPORT_TOTALS_2' THEN  SPACE(50)
END AS F,
CASE
	WHEN row_type = 'REPORT_HEADER_1' THEN  SPACE(50) 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'REPORT_HEADER_3' THEN  SPACE(50)
	WHEN row_type = 'DETAIL' THEN FORMAT(invoice_total, '#,###,###,##0.00') 
	WHEN row_type = 'REPORT_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_HEADER_3' THEN 'AR_amount'
	WHEN row_type = 'GROUP_FOOTER_1' THEN  SPACE(50) 
	WHEN row_type = 'GROUP_FOOTER_2' THEN  SPACE(50)
	WHEN row_type = 'GROUP_SUBTOTAL' THEN FORMAT(invoice_total, '#,###,###,##0.00')
	WHEN row_type = 'REPORT_TOTALS_2' THEN FORMAT(invoice_total, '#,###,###,##0.00')
END AS G
INTO ##AR_Summary_Report
FROM @report_out 
ORDER BY accountmate_db, eor_row_number, row_sort, am_customer_num, invoice_num

SELECT 
CONCAT('"', RTRIM(A), '",',
'"', RTRIM(B), '",',
'"', RTRIM(C), '",',
'"', RTRIM(D), '",',
'"', RTRIM(E), '",',
'"', RTRIM(F), '",',
'"', RTRIM(G), '"') AS AR_Summary_Report_CAPS
INTO ##AR_Summary_Report_CSV
FROM ##AR_Summary_Report;

--select * from ##AR_Summary_Report_csv
--select * from ##AR_Summary_Report
--select * from @report_out 



SET @message_body = CONCAT(@message_body, '');

SET @file_name = REPLACE(@file_name, 'ar_CAPS_', 'ar_summary_CAPS_')

EXEC msdb.dbo.sp_send_dbmail
@recipients = N'dbilka@capspayroll.com;',
@copy_recipients = N'Elina.Bekkerman@castandcrew.com; knham@capspayroll.com; Katarina.Obradovic@castandcrew.com;',
-- @copy_recipients = N'Lena.Kegham@castandcrew.com; PMaharatha@capspayroll.com; bpatil@capspayroll.com; Elina.Bekkerman@castandcrew.com; knham@capspayroll.com; Katarina.Obradovic@castandcrew.com;',
-- @copy_recipients = N'sasealu@capspayroll.com',
@subject = N'TEST (2nd TEST - fix EOR/Report Totals)- AR Summary Report - The following invoices have been processed' ,
@body = @message_body,
@body_format = 'text',
@query= 'SET NOCOUNT ON; SELECT * FROM ##AR_Summary_Report_csv',
@attach_query_result_as_file=1,
@query_result_header=0,
@query_attachment_filename = @file_name,
-- @query_result_separator = '',
 @exclude_query_output =1,
 @query_result_no_padding= 1;

IF OBJECT_ID('tempdb..##AR_Summary_Report') IS NOT NULL
	DROP TABLE ##AR_Summary_Report

IF OBJECT_ID('tempdb..##AR_Summary_Report_csv') IS NOT NULL
	DROP TABLE ##AR_Summary_Report_csv

/*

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

server: mail.capsop.local
port: 25
e-mail: sqlmail@capspayroll.com
anonymous authentication



*/
END
