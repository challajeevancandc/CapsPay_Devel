SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER OFF
GO


CREATE PROCEDURE [CapsPay].[rp_cod_ach] (@P_Checkdate_From DATETIME,
                                    @P_Checkdate_To   DATETIME,
                                    @P_Sort_By        VARCHAR(50),
                                    @P_Eor_Id         INT,
                                    @P_User_Id        INT)
AS
  BEGIN
      DECLARE
        @Message_Body VARCHAR(Max),
        @File_Name    VARCHAR(Max),
		@Separator   CHAR(1);
		-- select 'Réunion', cast('Réunion' as varchar(100)) COLLATE SQL_Latin1_General_CP1_CI_AS
      -- EXEC Capspay.rp_cod_ach '2017-09-08', '2017-09-11', 'Batch', null, 707
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..##ar_cod_ach_report') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report

      IF OBJECT_ID('tempdb..##ar_cod_ach_report_csv') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report_csv

      IF @P_Checkdate_From IS NOT NULL
         AND @P_Checkdate_To IS NULL
        SET @P_Checkdate_To = @P_Checkdate_From;

	
	DECLARE @ar_cod_ach_report TABLE
	(
	     [Payroll Coordinator] CHAR(100) COLLATE SQL_Latin1_General_CP1_CI_AS,
          Corp_Code CHAR(8)  COLLATE SQL_Latin1_General_CP1_CI_AS,
		  Office  CHAR(10)  COLLATE SQL_Latin1_General_CP1_CI_AS,
		  Client  CHAR(100)  COLLATE SQL_Latin1_General_CP1_CI_AS,
          Project CHAR(45)  COLLATE SQL_Latin1_General_CP1_CI_AS,
          [Invoice Group]  BIGINT,
          [Invoice Number] BIGINT,
          Batch BIGINT,
		  [Status]  CHAR(15)  COLLATE SQL_Latin1_General_CP1_CI_AS,
		  [Pay Date] DATETIME,
		  [Is ACH Debit]  CHAR(10)  COLLATE SQL_Latin1_General_CP1_CI_AS,
		  [Funds Received]  CHAR(10)  COLLATE SQL_Latin1_General_CP1_CI_AS,
		  [ACH Debit Approve Date] DATETIME,
		  [Approved By]  CHAR(100)  COLLATE SQL_Latin1_General_CP1_CI_AS,
		  [Is Finalized]  CHAR(10)  COLLATE SQL_Latin1_General_CP1_CI_AS
	);


	     INSERT INTO @ar_cod_ach_report
		 (
	     [Payroll Coordinator],
          Corp_Code,
		  Office,
		  Client,
          Project,
          [Invoice Group],
          [Invoice Number],
          Batch,
		  [Status],
		  [Pay Date],
		  [Is ACH Debit],
		  [Funds Received],
		  [ACH Debit Approve Date],
		  [Approved By],
		  [Is Finalized]
		  )
      SELECT    CAST(concat(RTRIM(LTRIM(u2.last_name)), CASE
                                                     WHEN u2.last_name IS NOT NULL THEN
                                                       ','
                                                     ELSE
                                                       ''
                                                   END, CASE
                                                          WHEN u2.last_name IS NOT NULL THEN
                                                            SPACE(1)
                                                          ELSE
                                                            ''
                                                        END, RTRIM(LTRIM(u2.first_name))) as varchar(100)) COLLATE SQL_Latin1_General_CP1_CI_AS AS [Payroll Coordinator],
                cast(eor.corp_code as varchar(8)) COLLATE SQL_Latin1_General_CP1_CI_AS,
                cast(ofc.office_abrev as varchar(10)) COLLATE SQL_Latin1_General_CP1_CI_AS AS Office,
                cast(cli.client_name as varchar(100)) COLLATE SQL_Latin1_General_CP1_CI_AS AS Client,
                cast(proj.proj_name as varchar(45)) COLLATE SQL_Latin1_General_CP1_CI_AS AS Project,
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
                CAST(CASE
                  WHEN (isnull(ig.is_ach_debit, 0) = 1 OR (inv.credit_terms LIKE '%COD ACH%')) THEN
                    'Yes'
                  ELSE
                    'No'
                END as varchar(8)) COLLATE SQL_Latin1_General_CP1_CI_AS AS [Is ACH Debit],
                CAST(CASE
                  WHEN isnull(ig.is_ach_debit_approved, 0) = 1 THEN
                    'Yes'
                  ELSE
                    'No'
                END as varchar(8)) COLLATE SQL_Latin1_General_CP1_CI_AS AS [Funds Received],
                ig.ach_debit_approve_date AS [ACH Debit Approve Date],
                cast(concat(RTRIM(LTRIM(u.last_name)), CASE
                                                    WHEN u.last_name IS NOT NULL THEN
                                                      ','
                                                    ELSE
                                                      ''
                                                  END, CASE
                                                         WHEN u.last_name IS NOT NULL THEN
                                                           SPACE(1)
                                                         ELSE
                                                           ''
                                                       END, RTRIM(LTRIM(u.first_name))) as varchar(100)) COLLATE SQL_Latin1_General_CP1_CI_AS AS [Approved By],
                CAST(CASE
                  WHEN isnull(ig.is_finalized, 0) = 1 THEN
                    'Yes'
                  ELSE
                    'No'
                END as varchar(8)) COLLATE SQL_Latin1_General_CP1_CI_AS AS [Is Finalized]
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
      LEFT JOIN Capspay.Sys_Security_User u2 (Nolock) ON coord.coordinator_user_id = u2.security_user_id
                                                         AND coord.is_deleted = 0
                                                         AND u2.is_deleted = 0
      WHERE     (ig.is_ach_debit = 1 OR (inv.credit_terms like '%COD ACH%'))
                AND (@P_Checkdate_From IS NULL
                      OR ig.ACH_Debit_Approve_Date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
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

/*
		 
 	      ALTER TABLE ##ar_cod_ach_report ALTER COLUMN [Payroll Coordinator] VARCHAR(250) COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
          ALTER TABLE ##ar_cod_ach_report ALTER COLUMN Corp_Code VARCHAR(8)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN Office  VARCHAR(10)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN Client  VARCHAR(100)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
          ALTER TABLE ##ar_cod_ach_report ALTER COLUMN Project VARCHAR(45)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN [Status]  VARCHAR(15)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN [Is ACH Debit]  VARCHAR(10)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN [Funds Received]  VARCHAR(10)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN [Approved By]  VARCHAR(25)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
		  ALTER TABLE ##ar_cod_ach_report ALTER COLUMN [Is Finalized]  VARCHAR(10)  COLLATE SQL_Latin1_General_Cp1_CI_AS_KI_WI;
*/

      SET @Message_Body = concat(@Message_Body, '<HTML><BODY><TABLE>');

	  /*
      SET @File_Name = concat('ar_cod_ach_', format(@P_Checkdate_From, 'yyyy_MM_dd'), '.csv')

      SELECT 2 AS record_order,
             [pay date],
             [invoice number],
			 cast(
			 concat('"', 
			 RTRIM([payroll coordinator]), '",', '"', 
			 RTRIM(corp_code), '",', '"', 
			 RTRIM(office), '",', '"', 
			 RTRIM(client), '",', '"', 
			 RTRIM(project), '",', '"', 
			 RTRIM([invoice group]), '",' , '"',
             RTRIM([invoice number]), '",', '"', 
			 RTRIM(batch), '",', '"', 
			 RTRIM([status]), '",', '"', 
			 RTRIM(FORMAT([pay date], 'MM/dd/yyyy')), '",', '"', 
			 RTRIM([is ach debit]), '",', '"', 
			 RTRIM([funds received]), '",', '"',
             FORMAT([ach debit approve date], 'MM/dd/yyyy'), '",', '"', 
			 RTRIM([approved by]), '",', '"', 
			 RTRIM([is finalized]), '"') AS VARCHAR(MAX))   COLLATE SQL_Latin1_General_CP1253_CI_AI
			 AS AR_Summary_Report_CAPS
      INTO   ##ar_cod_ach_report_csv
      FROM   @ar_cod_ach_report
      UNION ALL
      SELECT 1 AS record_order,
             @P_Checkdate_From AS [Pay Date],
             0 AS [Invoice Number],
             CAST(concat('"', RTRIM('Payroll_Coordinator'), '",', '"', RTRIM('EOR'), '",', '"', RTRIM('Office'), '",', '"', RTRIM('Client'), '",', '"', RTRIM('Project'), '",', '"', RTRIM('Invoice_Group'),
             '",',
             '"',
             RTRIM('Invoice_Number'), '",', '"', RTRIM('Batch'), '",', '"', RTRIM('Status'), '",', '"', RTRIM('Pay_Date'), '",', '"', RTRIM('Is_ACH_Debit'), '",', '"', RTRIM('Funds_Received'), '",',
             '"'
             ,
             RTRIM(
             'ACH_Debit_Approve_Date'), '",', '"', RTRIM('Approved_By'), '",', '"', RTRIM('Is_Finalized'), '"') AS VARCHAR(MAX))  COLLATE SQL_Latin1_General_CP1253_CI_AI
			  AS AR_Summary_Report_CAPS
			 -- @Recipients = N' fundsreceived@capspayroll.com;',

	  UPDATE ##ar_cod_ach_report_csv SET [AR_Summary_Report_CAPS] = CAST([AR_Summary_Report_CAPS] AS VARCHAR(MAX)) COLLATE SQL_Latin1_General_CP1253_CI_AI;
	  */



      SET @Message_Body = 
             concat(@Message_Body, 
				'<TR><TH valign="top" style="white-space:nowrap">Payroll_Coordinator</TH>', 
				'<TH valign="top" style="white-space:nowrap">EOR</TH>', 
				'<TH valign="top" style="white-space:nowrap">Office</TH>',
				'<TH valign="left" style="white-space:nowrap">Client</TH>',
				'<TH valign="left" style="white-space:nowrap">Project</TH>', 
				'<TH valign="top" style="white-space:nowrap">Inv_Grp</TH>', 
				'<TH valign="top" style="white-space:nowrap">Invoice #</TH>',
				'<TH valign="top" style="white-space:nowrap">Batch</TH>', 
				'<TH valign="top" style="white-space:nowrap">Status</TH>', 
				'<TH valign="top" style="white-space:nowrap">Pay_Date</TH>', 
				'<TH valign="top" style="white-space:nowrap">Is_ACH_Debit</TH>', 
				'<TH valign="top" style="white-space:nowrap">Funds_Received</TH>', 
				'<TH valign="top" style="white-space:nowrap">Approve_Date</TH>', 
				'<TH valign="top" style="white-space:nowrap">Approved_By</TH>', 
				'<TH valign="top" style="white-space:nowrap">Is_Finalized</TH></TR>'
			  )
			 
			 -- @Recipients = N' fundsreceived@capspayroll.com;',




    SELECT @Message_Body =
			CONCAT(@Message_Body,
			 '<TR>',
			 '<TD valign="top" style="white-space:nowrap">',
			 [payroll coordinator], 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 corp_code, 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 office, 
			 '</TD><TD valign="left" style="white-space:nowrap">',
			 client, 
			 '</TD><TD valign="left" style="white-space:nowrap">',
			 project,
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 CONVERT(VARCHAR(15), [invoice group]),
			 '</TD><TD valign="top" style="white-space:nowrap">',
             CONVERT(VARCHAR(15), [invoice number]), 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 CONVERT(VARCHAR(15), batch), 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 [status], 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 FORMAT([pay date], 'MM/dd/yyyy'), 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 [is ach debit], 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 [funds received], 
			 '</TD><TD valign="top" style="white-space:nowrap">',
             FORMAT([ach debit approve date], 'MM/dd/yyyy'), 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 [approved by], 
			 '</TD><TD valign="top" style="white-space:nowrap">',
			 [is finalized],
			 '</TD>',
			 '</TR>'
			 )
      FROM   @ar_cod_ach_report
	  ORDER BY [Pay Date], [Invoice Number], [Client]
			 -- @Recipients = N' fundsreceived@capspayroll.com;',


     SET @Message_Body = CONCAT(@Message_Body, '</TABLE></BODY></HTML>');


	 -- @Recipients = N' fundsreceived@capspayroll.com;',
	 -- @Recipients = N'capsar@castandcrew.com;',
	  SET @Separator = CHAR(9);
      EXEC Msdb.Dbo.sp_send_dbmail
--		  @Recipients = 'dbilka@capspayroll; dwayne.bilka@castandcrew.com',
--		@Recipients = 'dwayne.bilka@castandcrew.com',
        @Recipients = N'capsar@castandcrew.com; ar@capspayroll.com',
        @Copy_Recipients = N'dperera@capspayroll.com; rcampos@capspayroll.com; rportillo@capspayroll.com; jguzman@capspayroll.com; jallen@capspayroll.com; jhernandez@capspayroll.com; ddeangelis@capspayroll.com; dwayne.bilka@castandcrew.com;',
        @Profile_Name = 'Exceptions',
        @Subject = N'AR COD ACH Receipt',
        @Body = @Message_Body,
        @Body_Format = 'html'
--        @Query= 'SET NOCOUNT ON; SELECT [AR_Summary_Report_CAPS] FROM ##ar_cod_ach_report_csv ORDER BY record_order, [Pay Date], [Invoice Number]',
--        @Attach_Query_Result_As_File=1,
--        @Query_Result_Header=0,
--        @Query_Attachment_Filename = @File_Name,
--        @query_result_separator = @Separator,
--        @Exclude_Query_Output =1,
--        @Query_Result_No_Padding= 1
		;

	  PRINT @Message_Body;

      IF OBJECT_ID('tempdb..##ar_cod_ach_report') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report

      IF OBJECT_ID('tempdb..##ar_cod_ach_report_csv') IS NOT NULL
        DROP TABLE ##ar_cod_ach_report_csv
  END 

GO


