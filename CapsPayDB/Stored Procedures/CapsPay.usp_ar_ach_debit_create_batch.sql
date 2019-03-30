SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[usp_ar_ach_debit_create_batch]
(
    @P_Payment_Due_Date_From DATE,
    @P_Payment_Due_Date_To   DATE,
	@P_Create_NACHA_Data     TINYINT,
	@P_ACH_Payment_Effective DATE,
    @P_Eor_Id                TINYINT,
    @P_User_Id               INT,
	@P_Bank_No				 VARCHAR(10) = NULL
)
AS
BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	DECLARE @ACH_Rows BIGINT;
	DECLARE @Bank_Id BIGINT
	DECLARE @id BIGINT;



	SELECT inv.Invoice_Id, p.Invoice_Payment_Id, 
		p.[Individual_Id_Number], 
		p.[Individual_Name], p.[Amount], 
		p.[Bank_Name], p.[Bank_Route], 
		p.[Bank_Acct], p.[Acct_Type],
		p.[Addenda_Data],
		p.[ACH_Debit_Consolidate_To_One_Transaction],
		p.Payment_Processed_On
	INTO #ach_rows
	FROM [CapsPay].[Pr_Invoice] inv
	JOIN [CapsPay].[Pr_Invoice_Payment] p
		ON p.invoice_id = inv.invoice_id
		AND p.is_deleted = 0
		AND inv.is_deleted = 0
	WHERE [Invoice_Payment_Batch_Id] IS NULL
	AND p.Payment_processed_on
	BETWEEN 
		CASE WHEN @P_Payment_Due_Date_From IS NULL THEN DATEADD(YEAR, -5, GETDATE()) ELSE @P_Payment_Due_Date_From END 
		AND 
		CASE WHEN @P_Payment_Due_Date_To IS NULL THEN DATEADD(YEAR, 5, GETDATE()) ELSE @P_Payment_Due_Date_To END
	SET @ACH_Rows = @@ROWCOUNT;
	IF @ACH_Rows = 0
		SET @id = 0
	PRINT CONCAT('ACH ROWS: ', CONVERT(VARCHAR(MAX), @ACH_Rows));
	
	/*
	AND p.[ACH_Debit_Consolidate_To_One_Transaction] = 0
	UNION ALL
	SELECT MIN(inv.Invoice_Id) AS Invoice_Id, MIN(p.Invoice_Payment_Id) AS Invoice_Payment_Id, 
		p.[Individual_Id_Number], 
		p.[Individual_Name], SUM(p.[Amount]) AS Amount, 
		p.[Bank_Name], p.[Bank_Route], 
		p.[Bank_Acct], p.[Acct_Type],
		p.[Addenda_Data]
	FROM [CapsPay].[Pr_Invoice] inv
	JOIN [CapsPay].[Pr_Invoice_Payment] p
		ON p.invoice_id = inv.invoice_id
		AND p.is_deleted = 0
		AND inv.is_deleted = 0
	WHERE [Invoice_Payment_Batch_Id] IS NULL
	AND inv.Payment_Due_On <= @invoice_due_date
	AND p.[ACH_Debit_Consolidate_To_One_Transaction] = 1
	GROUP BY 
		p.[Individual_Id_Number], 
		p.[Individual_Name], 
		p.[Bank_Name], 
		p.[Bank_Route], 
		p.[Bank_Acct], 
		p.[Acct_Type];
	*/

	IF (@ACH_Rows > 0)
	BEGIN
		SELECT TOP 1 @Bank_Id = Bank_Id FROM CapsPay.aa_bank WHERE eor_id = @P_Eor_Id and Bank_No = @P_Bank_No AND Is_Deleted = 0;
		IF @P_ACH_Payment_Effective IS NULL
			SET @P_ACH_Payment_Effective = @P_Payment_Due_Date_From;
		INSERT INTO [CapsPay].[Pr_Invoice_Payment_Batch]
		(Batch_Total, Total_Invoices_Paid, Batch_File_Name, Batch_Processed_On, Bank_Id)
		SELECT SUM(amount) AMOUNT, 
			COUNT(*) AS number, 
			CONCAT('ar_ach_', CASE WHEN @P_Eor_Id = 1 THEN 'CAPS' ELSE 'PALCC' END, '_' , FORMAT(@P_ACH_Payment_Effective, 'yyMMdd') , '_', FORMAT( GETDATE(), 'yyMMdd_HHmm'), '.txt') AS file_name,
			@P_ACH_Payment_Effective,
			@Bank_Id
		FROM #ach_rows
		SET @id = SCOPE_IDENTITY();

		UPDATE [Pr_Invoice_Payment]
			SET [Pr_Invoice_Payment].Invoice_Payment_Batch_Id = @id
		FROM [CapsPay].[Pr_Invoice_Payment]
		JOIN #ach_rows
		ON [Pr_Invoice_Payment].Invoice_Payment_Id = #ach_rows.Invoice_Payment_Id

      IF OBJECT_ID('tempdb..#ach_rows') IS NOT NULL
        DROP TABLE #ach_rows;


	END
	IF @P_Create_NACHA_Data = 1 AND @id > 0
	BEGIN
		EXEC CapsPay.usp_ar_ach_debit_create_nacha_data @id, @P_Eor_Id, @P_Bank_No;
	END
	SELECT Batch_File_Name, Batch_Data, Invoice_Payment_Batch_Id FROM [CapsPay].[Pr_Invoice_Payment_Batch] WHERE Invoice_Payment_Batch_Id = @id;

	RETURN @id;
END
GO
GRANT EXECUTE ON [CapsPay].[usp_ar_ach_debit_create_batch] TO [db_executor]
Go 
