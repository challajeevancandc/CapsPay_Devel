SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
-- select * from capspay.pr_invoice_payment_batch where batch_processed_on = '2017-05-30'
-- select * from capspay.eo_eor_employee_garnishment_credit order by 1 desc;
CREATE PROCEDURE [CapsPay].[rp_ar_ach_debit_summary] (@P_Payment_Processed_On DATE,
													  @P_Eor_Id              INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  -- SELECT * FROM capspay.pr_invoice_payment_batch order by batch_processed_on desc;
	  -- exec [CapsPay].[rp_ar_ach_debit_summary] '2018-01-10',3
	  	  DECLARE @Report_Grand_Total DECIMAL(18, 2);

      DECLARE @Invoice_List TABLE
        (
           invoice_num            BIGINT,
           payment_effective_date DATE,
           credit_terms           VARCHAR(10), 
           corp_code              VARCHAR(8),
		   Bank_Acct			  VARCHAR(20)
        );

	  DECLARE @Invoice_Summary_Totals TABLE
	  (
		   credit_terms VARCHAR(10),
		   credit_terms_subtotal DECIMAL(18, 2)
	  )

	  DECLARE @Invoice_Summary_Client_Totals TABLE
	  (
	       cc_prodco    BIGINT,
		   payment_effective_date DATETIME,
		   credit_terms VARCHAR(10),
		   client_subtotal DECIMAL(18, 2)
	  )

      INSERT INTO @Invoice_List
                  (invoice_num,
                   payment_effective_date,
                   credit_terms,
                   corp_code,
				   Bank_Acct)
      SELECT inv.invoice_num,
             b.batch_processed_on,
             inv.credit_terms,
             eor.corp_code,
			 pay.Bank_Acct
      FROM   Capspay.Pr_Invoice inv
      JOIN   Capspay.Pr_Invoice_Payment pay ON inv.invoice_id = pay.invoice_id
                                               AND pay.is_deleted = 0
                                               AND inv.is_deleted = 0
      JOIN   Capspay.Pr_Invoice_Payment_Batch b ON pay.invoice_payment_batch_id = b.invoice_payment_batch_id
                                                   AND b.is_deleted = 0
                                                   AND b.batch_processed_on = @P_Payment_Processed_On
      JOIN   Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                            AND ig.is_deleted = 0
      JOIN   Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                   AND eor.is_deleted = 0
                                   AND (@P_Eor_Id IS NULL
                                         OR ig.eor_id = @P_Eor_Id)

      SELECT s.[cc_prodco]
			,s.[cc_project]
			,s.[client_name]
			,s.[proj_name]
			,s.[invoice_num]
			,s.[invoice_total]
			,s.[invoice_date]
			,s.[email]
			,s.[Production_Company]
			,s.[invoice_id]
            ,l.payment_effective_date
            ,l.credit_terms
            ,l.corp_code
			,l.Bank_Acct
			,CONVERT(DECIMAL(18, 2), 0) AS credit_terms_subtotal
			,CONVERT(DECIMAL(18, 2), 0) AS client_subtotal
			,Dense_rank()
                  OVER(
                    Partition BY l.payment_effective_date, l.corp_code, l.credit_terms
                    ORDER BY l.payment_effective_date ASC, l.corp_code ASC, l.credit_terms DESC, s.client_name DESC, s.invoice_num DESC ) AS credit_terms_row_id
			,Dense_rank()
                  OVER(
                    Partition BY l.payment_effective_date, l.corp_code, l.credit_terms, s.[client_name]
                    ORDER BY l.payment_effective_date ASC, l.corp_code ASC, l.credit_terms DESC, s.client_name, s.invoice_num DESC) AS client_row_id
	  INTO #tReport
      FROM   Capspay.Vw_Invoice_Summary s
      JOIN   @Invoice_List l ON s.invoice_num = l.invoice_num
	  ORDER BY l.payment_effective_date, l.corp_code, l.credit_terms, s.client_name, s.invoice_num;


	  INSERT INTO @Invoice_Summary_Totals (credit_terms, credit_terms_subtotal)
      SELECT credit_terms, SUM(invoice_total) invoice_total
	  FROM #tReport
	  GROUP BY credit_terms;

	  UPDATE t SET t.credit_terms_subtotal = s.credit_terms_subtotal FROM #tReport t JOIN @Invoice_Summary_Totals s ON t.credit_terms = s.credit_terms AND t.credit_terms_row_id = 1;

	  INSERT INTO @Invoice_Summary_Client_Totals (payment_effective_date, cc_prodco, credit_terms, client_subtotal)
      SELECT payment_effective_date, cc_prodco, credit_terms, SUM(invoice_total) invoice_total
	  FROM #tReport
	  GROUP BY payment_effective_date, cc_prodco, credit_terms;

	  UPDATE t SET t.client_subtotal = s.client_subtotal FROM #tReport t JOIN @Invoice_Summary_Client_Totals s ON t.credit_terms = s.credit_terms AND t.cc_prodco = s.cc_prodco AND t.payment_effective_date = s.payment_effective_date AND t.client_row_id = 1;


	  SELECT @Report_Grand_Total = SUM(ISNULL(invoice_total, 0)) FROM #tReport;

	  SELECT * 
	  FROM #tReport 
	  ORDER BY corp_code, credit_terms, Client_Name, Invoice_Num;
	  

      DECLARE
        @Cc_Prodco              BIGINT,
        @Cc_Project             BIGINT,
        @Client_Name            VARCHAR(100),
        @Proj_Name              VARCHAR(45),
        @Invoice_Num            BIGINT,
        @Invoice_Total          DECIMAL(18, 2),
        @Invoice_Date           DATETIME,
        @Email                  VARCHAR(100),
        @Production_Company     VARCHAR(100),
        @Payment_Effective_Date DATE,
        @Credit_Terms           VARCHAR(10),
        @Corp_Code              VARCHAR(8),
		@Credit_Terms_Subtotal  DECIMAL(18, 2),
		@Client_Subtotal  DECIMAL(18, 2),
		@credit_terms_row_id	BIGINT,
		@client_row_id			BIGINT;

      DECLARE
        @Message_Body     VARCHAR(Max) = '<body><table width="100%">',
        @Invoice_Line_Out VARCHAR(Max) = SPACE(0);
		/*
      DECLARE C1 CURSOR FOR
        SELECT cc_prodco,
               cc_project,
               client_name,
               proj_name,
               s.invoice_num,
               invoice_total,
               invoice_date,
               email,
               production_company,
               l.payment_effective_date,
               l.credit_terms,
               l.corp_code,
			   st.credit_terms_subtotal
        FROM   Capspay.Vw_Invoice_Summary s
        JOIN   @Invoice_List l ON s.invoice_num = l.invoice_num
		JOIN   @Invoice_Summary_Totals st on l.credit_terms = st.credit_terms
		ORDER BY l.credit_terms;
		*/
      DECLARE C1 CURSOR FOR
        SELECT cc_prodco,
               cc_project,
               client_name,
               proj_name,
               invoice_num,
               invoice_total,
               invoice_date,
               email,
               production_company,
               payment_effective_date,
               credit_terms,
               corp_code,
			   credit_terms_subtotal,
			   client_subtotal,
			   credit_terms_row_id,
			   client_row_id
		FROM #tReport
		ORDER BY payment_effective_date, corp_code, credit_terms, client_name, invoice_num, credit_terms_row_id DESC, client_row_id DESC;


      OPEN C1

      FETCH Next FROM C1 INTO @Cc_Prodco,
                              @Cc_Project,
                              @Client_Name,
                              @Proj_Name,
                              @Invoice_Num,
                              @Invoice_Total,
                              @Invoice_Date,
                              @Email,
                              @Production_Company,
                              @Payment_Effective_Date,
                              @Credit_Terms,
                              @Corp_Code,
							  @Credit_Terms_Subtotal,
							  @Client_Subtotal,
							  @credit_terms_row_id,
							  @client_row_id

      WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Invoice_Line_Out = '';
            SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<tr>', '<td valign="top" style="white-space:nowrap">', 'Emailed To: ', isnull(@Email, 'no email address found'), '</td>', '</tr>', CHAR(13), CHAR(10));
            SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<tr>', '<td valign="top" style="white-space:nowrap">', 'The following invoices are being processed for Direct Debit on ',
                                    format(isnull(@Payment_Effective_Date, GETDATE()), 'MM/dd/yyyy'), ':</td>', '</tr>', CHAR(13), CHAR(10)
                                    );
            SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<strong><b><tr>',
'<td valign="top" style="white-space:nowrap"><u>Prod</u></td><td valign="top" style="white-space:nowrap"><u>Proj</u></td><td valign="top" style="white-space:nowrap"><u>Production Name</u></td><td valign="top" style="white-space:nowrap"><u>Project Title</u></td><td valign="top" style="white-space:nowrap"><u>Invoice #</u></td><td valign="top" style="white-space:nowrap"><u>Invoice Date</u></td><td valign="top" style="white-space:nowrap"><u>Invoice Total</u></td><td valign="top" style="white-space:nowrap"><u>', @Credit_Terms, '</u></td>'
, '</tr>', CHAR(13), CHAR(10));
    SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<tr>', '<td valign="top" style="white-space:nowrap">', @Cc_Prodco, '</td><td valign="top" style="white-space:nowrap">', @Cc_Project, '</td><td valign="left" style="white-space:nowrap">', @Client_Name, '</td>',
                            @Proj_Name,
                                                    '</td><td valign="top" style="white-space:nowrap">', @Invoice_Num, '</td><td valign="left" style="white-space:nowrap">', format(@Invoice_Date, 'MM/dd/yyyy'), '</td><td valign="top" style="white-space:nowrap">',
                            format(@Invoice_Total, '#,##0.00'), '</td>',
							
                                                    '</tr></b></strong>', CHAR(13), CHAR(10));
    SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<tr><td></td></tr>', CHAR(13), CHAR(10));
    SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
	-- print concat('client_row_id = ', convert(varchar, @client_row_id));
	IF @client_row_id = 1
	BEGIN
		SET @Invoice_line_out = CONCAT('<b><u><tr><td></td>', '<td valign="top" style="white-space:nowrap">Total for: ', @Cc_Prodco, '</td>', '<td valign="top" style="white-space:nowrap">', '</td><td valign="left" style="white-space:nowrap">', @Client_Name, '</td><td valign="left" style="white-space:nowrap">',  '</td><td valign="top" style="white-space:nowrap">',
                            format(@Client_SubTotal, '#,##0.00'), '</td></tr></u></b>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
		SET @Invoice_line_out = concat('<tr><td></td></tr>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
    END

	IF @credit_terms_row_id = 1
	BEGIN
		SET @Invoice_line_out = CONCAT('<tr><td></td></tr>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
		SET @Invoice_line_out = CONCAT('<b><u><tr><td></td>', '<td valign="top" style="white-space:nowrap">Grand Total for: ', @Credit_Terms, '</td>', '<td valign="top" style="white-space:nowrap">', '</td><td valign="left" style="white-space:nowrap">', '</td><td valign="left" style="white-space:nowrap">',  '</td><td valign="top" style="white-space:nowrap">',
                            format(@Credit_terms_subtotal, '#,##0.00'), '</td></tr></u></b>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
		SET @Invoice_line_out = concat('<tr><td></td></tr>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
    END


    FETCH Next FROM C1 INTO @Cc_Prodco,
                            @Cc_Project,
                            @Client_Name,
                            @Proj_Name,
                            @Invoice_Num,
                            @Invoice_Total,
                            @Invoice_Date,
                            @Email,
                            @Production_Company,
                            @Payment_Effective_Date,
                            @Credit_Terms,
                            @Corp_Code,
							@Credit_Terms_Subtotal,
							@Client_Subtotal,
							@credit_terms_row_id,
							@client_row_id
END

    CLOSE C1;

    DEALLOCATE C1;
		SET @Invoice_line_out = CONCAT('<tr><td></td></tr>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
		SET @Invoice_line_out = CONCAT('<b><u><tr><td></td>', '<td valign="top" style="white-space:nowrap">Report Total  ', '</td>', '<td valign="top" style="white-space:nowrap">', '</td><td valign="left" style="white-space:nowrap">', '</td><td valign="left" style="white-space:nowrap">',  '</td><td valign="top" style="white-space:nowrap">',
                            format(@Report_Grand_Total, '#,##0.00'), '</td></tr></u></b>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);
		SET @Invoice_line_out = concat('<tr><td></td></tr>', CHAR(13), CHAR(10));
		SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);

    SET @Message_Body = concat(@Message_Body, '</table></body>');
	PRINT @Message_Body;

      -- @Recipients = N'laurie.london@castandcrew.com; accounts_receivable@castandcrew.com;',
    EXEC Msdb.Dbo.sp_send_dbmail
      @Recipients = N'laurie.london@castandcrew.com; accounts_receivable@castandcrew.com; ar@capspayroll.com',
      @Copy_Recipients = N'syoo@capspayroll.com; ajaffery@capspayroll.com; dwayne.bilka@castandcrew.com;',
      @Subject = N'AR Summary Report - The following invoices are being processed for Direct Debit',
      @Profile_Name = 'CapsAR',
      @Body = @Message_Body,
      @Body_Format = 'html';

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tTotals') IS NOT NULL
        DROP TABLE #tTotals

      IF OBJECT_ID('tempdb..#tReport') IS NOT NULL
        DROP TABLE #tReport

	  PRINT @Message_Body;
END 

GO
GRANT EXECUTE ON  [CapsPay].[rp_ar_ach_debit_summary] TO [db_executor]
GO
