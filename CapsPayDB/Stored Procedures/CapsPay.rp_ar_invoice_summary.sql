SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_ar_invoice_summary] (@Invoice_Date DATETIME,
                                                   @File_Name    VARCHAR(200))
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  -- exec [Capspay].[rp_ar_invoice_summary] '2017-09-01', 'ar_CAPS_170901_1709012332.csv'
      DECLARE @Invoice_List TABLE
        (
           accountmate_db  VARCHAR(45),
           invoice_num     BIGINT,
           am_customer_num VARCHAR(15),
           invoice_type    VARCHAR(20),
           invoice_date    DATETIME,
           cc_prodco       BIGINT,
           cc_project      BIGINT,
           invoice_total   DECIMAL(18, 2),
           invoice_count   BIGINT,
           row_type        VARCHAR(20),
           row_sort        VARCHAR(20),
           comments1       VARCHAR(100),
           comments2       VARCHAR(100)
        );
      DECLARE @Report_Out TABLE
        (
           row_number      BIGINT,
           eor_row_number  BIGINT,
           accountmate_db  VARCHAR(45),
           invoice_num     BIGINT,
           am_customer_num VARCHAR(15),
           invoice_type    VARCHAR(20),
           invoice_date    DATETIME,
           cc_prodco       BIGINT,
           cc_project      BIGINT,
           invoice_total   DECIMAL(18, 2),
           invoice_count   BIGINT,
           row_type        VARCHAR(20),
           row_sort        VARCHAR(20),
           comments1       VARCHAR(100),
           comments2       VARCHAR(100)
        );
      DECLARE @Message_Body VARCHAR(Max) = '';

      IF OBJECT_ID('tempdb..##AR_Summary_Report') IS NOT NULL
        DROP TABLE ##ar_summary_report

      IF OBJECT_ID('tempdb..##AR_Summary_Report_csv') IS NOT NULL
        DROP TABLE ##ar_summary_report_csv

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_num,
                   am_customer_num,
                   invoice_type,
                   invoice_date,
                   cc_prodco,
                   cc_project,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             invoice_num,
             MIN(am_customer_num) AS am_customer_num,
             'INV' AS invoice_type,
             ig.pay_date,
             MIN(cc_prodco) AS cc_prodco,
             MIN(cc_project) AS cc_project,
             'DETAIL',
             'DDDDDDDDDD'
      FROM   Capspay.Pr_Invoice_Group ig
      JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                       AND ig.is_deleted = 0
                                       AND inv.is_deleted = 0
      JOIN   Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                    AND ba.is_deleted = 0
                                    AND inv.is_deleted = 0
      JOIN   Capspay.Cl_Project proj ON proj.project_id = ba.project_id
                                        AND proj.is_deleted = 0
      JOIN   Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                      AND cli.is_deleted = 0
      JOIN   Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                   AND eor.is_deleted = 0
      WHERE  ig.is_sent_to_accounting = 1
             AND ig.pay_date = @Invoice_Date
      GROUP  BY
        eor.accountmate_db,
        inv.invoice_num,
        ig.pay_date
      ORDER  BY
        accountmate_db,
        invoice_num,
        am_customer_num,
        cc_prodco,
        cc_project

      UPDATE List
      SET    List.invoice_total = summ.invoice_total,
             invoice_type = CASE
                              WHEN summ.invoice_total <= 0 THEN
                                'CM'
                              ELSE
                                'INV'
                            END
      FROM   @Invoice_List list
             JOIN Capspay.Vw_Invoice_Summary summ ON summ.invoice_num = list.invoice_num

		/* 2017-08-31
      DELETE FROM @Invoice_List
      WHERE  isnull(invoice_total, 0) = 0;
	  */
      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             SUM(invoice_total) invoice_total,
             COUNT(*) AS invoice_count,
             'GROUP_SUBTOTAL',
             'SSSSSSSSSS'
      FROM   @Invoice_List
      WHERE  row_type = 'DETAIL'
      GROUP  BY
        accountmate_db

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort,
                   comments1,
                   comments2)
      SELECT '',
             0,
             0,
             'REPORT_HEADER_1',
             'AAAHEADER1',
             'Report_date',
             GETDATE()

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort,
                   comments1,
                   comments2)
      SELECT '',
             0,
             0,
             'REPORT_HEADER_2',
             'AAAHEADER2',
             'File name',
             @File_Name

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             0,
             0,
             'REPORT_HEADER_3',
             'BBBHEADER1'
      FROM   @Invoice_List
      WHERE  LEN(RTRIM(isnull(accountmate_db, ''))) > 0
      GROUP  BY
        accountmate_db

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             0,
             0 AS invoice_count,
             'GROUP_HEADER_3',
             'CCCHEADER3'
      FROM   @Invoice_List
      WHERE  LEN(RTRIM(isnull(accountmate_db, ''))) > 0
      GROUP  BY
        accountmate_db

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             0,
             0 AS invoice_count,
             'GROUP_HEADER_2',
             'CCCHEADER2'
      FROM   @Invoice_List
      WHERE  LEN(RTRIM(isnull(accountmate_db, ''))) > 0
      GROUP  BY
        accountmate_db

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             0,
             0,
             'GROUP_FOOTER_1',
             'TTTTTTTTT1'
      FROM   @Invoice_List
      WHERE  LEN(RTRIM(isnull(accountmate_db, ''))) > 0
      GROUP  BY
        accountmate_db

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT accountmate_db,
             0,
             0,
             'GROUP_FOOTER_2',
             'TTTTTTTTT2'
      FROM   @Invoice_List
      WHERE  LEN(RTRIM(isnull(accountmate_db, ''))) > 0
      GROUP  BY
        accountmate_db

      INSERT INTO @Invoice_List
                  (accountmate_db,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort)
      SELECT 'ZZZZZZZZZ8',
             SUM(invoice_total),
             COUNT(*),
             'REPORT_TOTALS_2',
             'ZZZZZZZZZ8'
      FROM   @Invoice_List
      WHERE  LEN(RTRIM(isnull(accountmate_db, ''))) > 0
             AND row_type = 'DETAIL';

      INSERT INTO @Report_Out
                  (row_number,
                   eor_row_number,
                   accountmate_db,
                   invoice_num,
                   am_customer_num,
                   invoice_type,
                   invoice_date,
                   cc_prodco,
                   cc_project,
                   invoice_total,
                   invoice_count,
                   row_type,
                   row_sort,
                   comments1,
                   comments2)
      SELECT row_number()
               OVER(
                 ORDER BY accountmate_db, row_sort, row_type, am_customer_num, invoice_num) AS row_number,
             row_number()
               OVER(
                 Partition BY accountmate_db
                 ORDER BY accountmate_db, row_sort, row_type, am_customer_num, invoice_num) AS eor_row_number,
             accountmate_db,
             invoice_num,
             am_customer_num,
             invoice_type,
             invoice_date,
             cc_prodco,
             cc_project,
             invoice_total,
             invoice_count,
             row_type,
             row_sort,
             comments1,
             comments2
      FROM   @Invoice_List

      SELECT CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 comments1
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 comments1
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 CONVERT(VARCHAR(20), invoice_num)
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'invoice_num'
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 'accountmate_db'
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 concat('Total for ', accountmate_db, ':')
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 'Total for report'
             END AS A,
             CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 comments2
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 comments2
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 am_customer_num
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'am_customer_num'
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 accountmate_db
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 SPACE(50)
             END AS B,
             CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 invoice_type
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'Type'
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 format(invoice_count, '###,###')
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 format(invoice_count, '###,###')
             END AS C,
             CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 format(invoice_date, 'MM/dd/yyyy')
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'Invoice Date'
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 SPACE(50)
             END AS D,
             CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 CONVERT(VARCHAR(20), cc_prodco)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'CC_ProdCo'
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 SPACE(50)
             END AS E,
             CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 CONVERT(VARCHAR(20), cc_project)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'CC_Project'
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 SPACE(50)
             END AS F,
             CASE
               WHEN row_type = 'REPORT_HEADER_1' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'REPORT_HEADER_3' THEN
                 SPACE(50)
               WHEN row_type = 'DETAIL' THEN
                 format(invoice_total, '#,###,###,##0.00')
               WHEN row_type = 'REPORT_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_HEADER_3' THEN
                 'AR_amount'
               WHEN row_type = 'GROUP_FOOTER_1' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_FOOTER_2' THEN
                 SPACE(50)
               WHEN row_type = 'GROUP_SUBTOTAL' THEN
                 format(invoice_total, '#,###,###,##0.00')
               WHEN row_type = 'REPORT_TOTALS_2' THEN
                 format(invoice_total, '#,###,###,##0.00')
             END AS G
      INTO   ##ar_summary_report
      FROM   @Report_Out
      ORDER  BY
        accountmate_db,
        eor_row_number,
        row_sort,
        am_customer_num,
        invoice_num

      SELECT concat('"', RTRIM(a), '",', '"', RTRIM(b), '",', '"', RTRIM(c), '",', '"', RTRIM(d), '",', '"', RTRIM(e), '",', '"', RTRIM(f), '",', '"', RTRIM(g), '"') AS AR_Summary_Report_CAPS
      INTO   ##ar_summary_report_csv
      FROM   ##ar_summary_report;

      SET @Message_Body = concat(@Message_Body, '');
      SET @File_Name = REPLACE(@File_Name, 'ar_CAPS_', 'ar_summary_CAPS_')
--         @Recipients = N'accounts_receivable@castandcrew.com; Kiran.Gaddam@castandcrew.com; Elina.Bekkerman@castandcrew.com; Sharon.Babkes@castandcrew.com;',
	  SELECT * FROM ##AR_Summary_Report_csv;
      EXEC Msdb.Dbo.sp_send_dbmail
        @Recipients = N'accounts_receivable@castandcrew.com; Kiran.Gaddam@castandcrew.com; Elina.Bekkerman@castandcrew.com; Sharon.Babkes@castandcrew.com;',
        @Copy_Recipients = N'dwayne.bilka@castandcrew.com;',
        @Profile_Name = 'Exceptions',
        @Subject = N'AR Summary Report - The following invoices have been processed',
        @Body = @Message_Body,
        @Body_Format = 'text',
        @Query= 'SET NOCOUNT ON; SELECT * FROM ##AR_Summary_Report_csv',
        @Attach_Query_Result_As_File=1,
        @Query_Result_Header=0,
        @Query_Attachment_Filename = @File_Name,
        -- @query_result_separator = '',
        @Exclude_Query_Output =1,
        @Query_Result_No_Padding= 1;

      IF OBJECT_ID('tempdb..##AR_Summary_Report') IS NOT NULL
        DROP TABLE ##ar_summary_report

      IF OBJECT_ID('tempdb..##AR_Summary_Report_csv') IS NOT NULL
        DROP TABLE ##ar_summary_report_csv
  END

GO
GRANT EXECUTE ON  [CapsPay].[rp_ar_invoice_summary] TO [db_executor]
GO
