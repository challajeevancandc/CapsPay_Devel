SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [Capspay].[Rp_COD_Ach] (@P_Checkdate_From DATETIME,
                                    @P_Checkdate_To   DATETIME,
                                    @P_Sort_By        VARCHAR(50),
                                    @P_Eor_Id         INT,
                                    @P_User_Id        INT)
AS
  BEGIN
      DECLARE
        @Message_Body VARCHAR(Max),
        @File_Name    VARCHAR(Max);

      -- EXEC Capspay.rp_cod_ach '2017-06-28', '2017-06-28', 'Batch', null, 707
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..##ar_cod_ach_report') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report

      IF OBJECT_ID('tempdb..##ar_cod_ach_report_csv') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report_csv

      IF @P_Checkdate_From IS NOT NULL
         AND @P_Checkdate_To IS NULL
        SET @P_Checkdate_To = @P_Checkdate_From;

      SELECT    concat(RTRIM(LTRIM(u2.last_name)), CASE
                                                     WHEN u2.last_name IS NOT NULL THEN
                                                       ','
                                                     ELSE
                                                       ''
                                                   END, CASE
                                                          WHEN u2.last_name IS NOT NULL THEN
                                                            SPACE(1)
                                                          ELSE
                                                            ''
                                                        END, RTRIM(LTRIM(u2.first_name))) AS [Payroll Coordinator],
                eor.corp_code,
                ofc.office_abrev AS Office,
                cli.client_name AS Client,
                proj.proj_name AS Project,
                ig.invoice_group_id AS [Invoice Group],
                inv.invoice_num AS [Invoice Number],
                ba.batch_id AS Batch,
                UPPER(CASE
                        WHEN ig.is_sent_to_accounting = 1 THEN
                          'SENT TO GL'
                        ELSE
                          ig.status
                      END) AS Status,
                ig.pay_date AS [Pay Date],
                CASE
                  WHEN isnull(ig.is_ach_debit, 0) = 1 THEN
                    'Yes'
                  ELSE
                    'No'
                END AS [Is ACH Debit],
                CASE
                  WHEN isnull(ig.is_ach_debit_approved, 0) = 1 THEN
                    'Yes'
                  ELSE
                    'No'
                END AS [Funds Received],
                ig.ach_debit_approve_date AS [ACH Debit Approve Date],
                concat(RTRIM(LTRIM(u.last_name)), CASE
                                                    WHEN u.last_name IS NOT NULL THEN
                                                      ','
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN u.last_name IS NOT NULL THEN
                                                           SPACE(1)
                                                         ELSE
                                                           ''
                                                       END, RTRIM(LTRIM(u.first_name))) AS [Approved By],
                CASE
                  WHEN isnull(ig.is_finalized, 0) = 1 THEN
                    'Yes'
                  ELSE
                    'No'
                END AS [Is Finalized]
      INTO      ##ar_cod_ach_report
      FROM      Capspay.Pr_Invoice_Group ig (Nolock)
      JOIN      Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                   AND ig.is_deleted = 0
                                                   AND inv.is_deleted = 0
      JOIN      Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                AND ba.is_deleted = 0
      JOIN      Capspay.Cl_Project proj (Nolock) ON ba.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
      JOIN      Capspay.Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
      JOIN      Capspay.Aa_Eor eor (Nolock) ON eor.eor_id = ig.eor_id
                                               AND eor.is_deleted = 0
      LEFT JOIN [CapsPay].[Cl_Client_Coordinators] coord ON coord.client_id = cli.client_id
                                                            AND coord.is_deleted = 0
      LEFT JOIN Capspay.Ax_Office ofc (Nolock) ON ig.invoice_office_id = ofc.office_id
                                                  AND ofc.is_deleted = 0
      LEFT JOIN Capspay.Sys_Security_User u (Nolock) ON ig.ach_debit_approve_by = u.security_user_id
                                                        AND ig.is_deleted = 0
                                                        AND isnull(ig.is_ach_debit_approved, 0) = 1
      LEFT JOIN Capspay.Sys_Security_User u2 (Nolock) ON coord.coordinator_user_id = u2.security_user_id
                                                         AND coord.is_deleted = 0
                                                         AND u2.is_deleted = 0
      WHERE     ig.is_ach_debit = 1
                AND (@P_Checkdate_From IS NULL
                      OR ig.pay_date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
                AND ig.ach_debit_approve_date IS NOT NULL
      ORDER     BY
        CASE
          WHEN @P_Sort_By = 'Check Date' THEN
            CONVERT(VARCHAR(30), ig.pay_date)
          WHEN @P_Sort_By = 'Client' THEN
            cli.client_name
          WHEN @P_Sort_By = 'Invoice' THEN
            CONVERT(VARCHAR(10), inv.invoice_num)
          WHEN @P_Sort_By = 'Batch' THEN
            CONVERT(VARCHAR(10), ba.batch_id)
        END;

      SET @Message_Body = concat(@Message_Body, '');
      SET @File_Name = concat('ar_cod_ach_', format(@P_Checkdate_From, 'yyyy_MM_dd'), '.csv')

      SELECT 2 AS record_order,
             [pay date],
             [invoice number],
             concat('"', RTRIM([payroll coordinator]), '",', '"', RTRIM(corp_code), '",', '"', RTRIM(office), '",', '"', RTRIM(client), '",', '"', RTRIM(project), '",', '"', RTRIM([invoice group]),
             '",'
             ,
             '"',
             RTRIM([invoice number]), '",', '"', RTRIM(batch), '",', '"', RTRIM([status]), '",', '"', RTRIM([pay date]), '",', '"', RTRIM([is ach debit]), '",', '"', RTRIM([funds received]), '",', '"'
             ,
             RTRIM(
             [ach debit approve date]), '",', '"', RTRIM([approved by]), '",', '"', RTRIM([is finalized]), '"') AS AR_Summary_Report_CAPS
      INTO   ##ar_cod_ach_report_csv
      FROM   ##ar_cod_ach_report
      UNION ALL
      SELECT 1 AS record_order,
             @P_Checkdate_From AS [Pay Date],
             0 AS [Invoice Number],
             concat('"', RTRIM('Payroll Coordinator'), '",', '"', RTRIM('EOR'), '",', '"', RTRIM('Office'), '",', '"', RTRIM('Client'), '",', '"', RTRIM('Project'), '",', '"', RTRIM('Invoice Group'),
             '",',
             '"',
             RTRIM('Invoice Number'), '",', '"', RTRIM('Batch'), '",', '"', RTRIM('Status'), '",', '"', RTRIM('Pay Date'), '",', '"', RTRIM('Is ACH Debit'), '",', '"', RTRIM('Funds Received'), '",',
             '"'
             ,
             RTRIM(
             'ACH Debit Approve Date'), '",', '"', RTRIM('Approved By'), '",', '"', RTRIM('Is Finalized'), '"') AS AR_Summary_Report_CAPS

      EXEC Msdb.Dbo.sp_send_dbmail
        @Recipients = N' fundsreceived@capspayroll.com;',
        @Copy_Recipients = N'dwayne.bilka@castandcrew.com;',
        @Profile_Name = 'Exceptions',
        @Subject = N'AR COD ACH Report',
        @Body = @Message_Body,
        @Body_Format = 'text',
        @Query= 'SET NOCOUNT ON; SELECT [AR_Summary_Report_CAPS] FROM ##ar_cod_ach_report_csv ORDER BY record_order, [Pay Date], [Invoice Number]',
        @Attach_Query_Result_As_File=1,
        @Query_Result_Header=0,
        @Query_Attachment_Filename = @File_Name,
        -- @query_result_separator = '',
        @Exclude_Query_Output =1,
        @Query_Result_No_Padding= 1;

      IF OBJECT_ID('tempdb..##ar_cod_ach_report') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report

      IF OBJECT_ID('tempdb..##ar_cod_ach_report_csv') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report_csv
  END 
