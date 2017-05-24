SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_ar_ach_debit_summary] (@P_Payment_Processed_On DATE,
													  @P_Eor_Id               INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Invoice_List TABLE
        (
           invoice_num            BIGINT,
           payment_effective_date DATE,
           credit_terms           VARCHAR(10),
           corp_code              VARCHAR(8)
        );

      INSERT INTO @Invoice_List
                  (invoice_num,
                   payment_effective_date,
                   credit_terms,
                   corp_code)
      SELECT inv.invoice_num,
             b.batch_processed_on,
             inv.credit_terms,
             eor.corp_code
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

      SELECT s.*,
             l.payment_effective_date,
             l.credit_terms,
             l.corp_code
      FROM   Capspay.Vw_Invoice_Summary s
      JOIN   @Invoice_List l ON s.invoice_num = l.invoice_num;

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
        @Corp_Code              VARCHAR(8);
      DECLARE
        @Message_Body     VARCHAR(Max) = '<body><table width="100%">',
        @Invoice_Line_Out VARCHAR(Max) = SPACE(0);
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
               l.corp_code
        FROM   Capspay.Vw_Invoice_Summary s
        JOIN   @Invoice_List l ON s.invoice_num = l.invoice_num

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
                              @Corp_Code

      WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Invoice_Line_Out = '';
            SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<table><tr>', '<td>', 'Emailed To: ', isnull(@Email, 'no email address found'), '</td>', '</tr>');
            SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<tr>', '<td>', 'The following invoices are being processed for Direct Debit on ',
                                    format(isnull(@Payment_Effective_Date, GETDATE()), 'MM/dd/yyyy'), ':</td>', '</tr></table>'
                                    );
            SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<table><strong><b><tr>',
'<td align=right><u>Prod</u></td><td align=right><u>Proj</u></td><td align=left><u>Production Name</u></td><td align=left><u>Project Title</u></td><td align=right><u>Invoice #</u></td><td align=left><u>Invoice Date</u></td><td align=right><u>Invoice Total</u></td>'
, '</tr>');
    SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<tr>', '<td align=right>', @Cc_Prodco, '</td><td align=right>', @Cc_Project, '</td><td align=left>', @Client_Name, '</td><td align=left>',
                            @Proj_Name,
                                                    '</td><td align=right>', @Invoice_Num, '</td><td align=left>', format(@Invoice_Date, 'MM/dd/yyyy'), '</td><td align=right>',
                            format(@Invoice_Total, '#,##0.00'), '</td>',
                                                    '</tr></b></strong></table>');
    SET @Invoice_Line_Out = concat(@Invoice_Line_Out, '<table><tr><td></td></tr></table>');
    SET @Message_Body = concat(@Message_Body, @Invoice_Line_Out);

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
                            @Corp_Code
END

    CLOSE C1;

    DEALLOCATE C1;

    SET @Message_Body = concat(@Message_Body, '</table></body>');

    -- -- @copy_recipients = N'laurie.london@castandcrew.com; accounts_receivable@castandcrew.com;',
    EXEC Msdb.Dbo.sp_send_dbmail
      @Recipients = N'capsar@castandcrew.com;',
      @Copy_Recipients = N'dbilka@capspayroll.com;',
      @Subject = N'AR Summary Report - The following invoices are being processed for Direct Debit',
      @Profile_Name = 'CapsAR',
      @Body = @Message_Body,
      @Body_Format = 'html';

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys

END 

Go

GRANT EXECUTE ON [CapsPay].[rp_ar_ach_debit_summary] TO [db_executor]

Go 
