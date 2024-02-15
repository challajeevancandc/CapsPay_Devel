
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

	SET NOCOUNT ON;

	DECLARE @sub VARCHAR(100) = 'List of CAPSPAY Invoices Sent to GL but did not interface to Oracle on ' + CONVERT(VARCHAR, GETDATE(), 112);
	DECLARE @qry VARCHAR(1000);
	DECLARE @msg VARCHAR(250) = 'Attached is the report with list of CAPSPAY invoices that are sent to GL but did not interface to Oracle.';
	DECLARE @query NVARCHAR(1000);
	DECLARE @tab [CHAR](1) = CHAR(9)
	DECLARE @query_attachment_filename NVARCHAR(520) = 'Capspay_invoices_not_sent_to_Oracle_' + CONVERT(VARCHAR, GETDATE(), 112) + '.CSV';
	
	DROP TABLE IF EXISTS ##MissingInvoices
	CREATE TABLE ##MissingInvoices (
		[Key_ID]					[INT] NOT NULL IDENTITY (1,1)
		,[Invoice_Num]				BIGINT
		,[Invoice_Amount]			DECIMAL(18,2)
		,[Invoice_Balance]			DECIMAL(18,2)
		,[Invoice_Group_Id]			BIGINT
		,[Batch_ID]					BIGINT
		,[Batch_Type]				VARCHAR(15)
		,[Pay_Date]					DATE
		,[Is_Sent_To_Accounting]	BIT
		,[Hold_Release_On]			DATE
		,[Posted_To_AP]				DATETIME
		,[Posted_To_AR]				DATETIME
		,[EOR]						VARCHAR(8)
		,[Client_Name]				VARCHAR(100)
		,[Am_Customer_Num]			VARCHAR(15)
		,[Proj_Name]				VARCHAR(45)
	)
	
	
	INSERT INTO ##MissingInvoices
	SELECT
		inv.Invoice_Num,  
		ig.Invoice_Amount,
		inv.Invoice_Balance,
		ig.Invoice_Group_Id,
		pb.Batch_Id, 
		pb.Batch_Type,
		ig.Pay_Date,
		ig.Is_Sent_To_Accounting, 
		ig.Hold_Release_On,
		ig.Posted_To_AP, 
		ig.Posted_To_AR, 
		eor.Corp_Code, 
		cl.Client_Name, 
		cl.Am_Customer_Num, 
		proj.Proj_Name
	FROM CapsPay.Pr_Invoice inv
	JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND ig.Is_Deleted = 0
	JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
	JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted = 0
	JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted = 0
	Join Capspay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id and eor.Is_Deleted = 0
	WHERE inv.Is_Deleted = 0
	AND ig.Is_Sent_To_Accounting = 1
	AND year(ig.pay_date) >= 2023
	AND ig.Pay_date < CONVERT(DATE, GETDATE())
	AND (ig.Posted_to_AR IS NULL)
	ORDER BY inv.Invoice_Num, ig.pay_date

	--testing
	--SELECT [Invoice_Num],[Invoice_Balance],[Invoice_Group_Id],[Invoice_Amount],[Pay_Date],[Is_Sent_To_Accounting],[Hold_Release_On],[Posted_To_AP],[Posted_To_AR],[Batch_ID],[Batch_Type]
	--							 FROM ##MissingInvoices
	--							 ORDER BY [Invoice_Num],[Pay_Date]

	SELECT @msg = 'Please refer to the attached spread sheet for the report.';
	SELECT @query = 'SELECT [Invoice_Num],[Invoice_Amount],[Invoice_Balance],[Invoice_Group_Id],[Batch_ID],[Batch_Type],[Pay_Date],[Is_Sent_To_Accounting],[Hold_Release_On],[Posted_To_AP],[Posted_To_AR],[EOR],[Client_Name],[Am_Customer_Num],[Proj_Name]
								 FROM ##MissingInvoices
								 ORDER BY [Invoice_Num],[Pay_Date]
					';

	IF EXISTS (SELECT 1 FROM ##MissingInvoices)
	BEGIN
		EXEC msdb.dbo.sp_send_dbmail
			 @profile_name					= 'INDIA_DBA',
			 @recipients					= 'AR@capspayroll.com;EBS_Support@CastandCrew.com',
			 @copy_recipients				= 'AppSupport@capspayroll.com',
			 @body							= @msg,
			 @subject						= @sub,
			 @query							= @query,
			 @query_attachment_filename		= @query_attachment_filename,
			 @attach_query_result_as_file	= 1,
			 @query_result_separator		= @tab,
			 @query_result_no_padding		= 1
	END
	ELSE
	BEGIN
		SET @msg= 'There are no missing invoices today.'

		EXEC  msdb.dbo.sp_send_dbmail 
			@profile_name					= 'INDIA_DBA', 
			@recipients						= 'AR@capspayroll.com;EBS_Support@CastandCrew.com',
			@copy_recipients				= 'AppSupport@capspayroll.com',
			@body							= @msg,
			@subject						= @sub
	END

	DROP TABLE IF EXISTS ##MissingInvoices
