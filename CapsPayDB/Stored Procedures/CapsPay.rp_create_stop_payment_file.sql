SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_create_stop_payment_file] @P_Request_Date DATE,
														 @P_File_Name VARCHAR(250),
                                                         @P_Rpt_Format          VARCHAR(50),
                                                         @P_User_Id             BIGINT,
                                                         @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
      
          EXEC [CapsPay].[rp_create_stop_payment_file]
            @P_Request_date = '2019-03-25',
			@P_File_Name ='stop_20190325_1150.txt',
            @P_Rpt_Format = 'TXT',
            @P_User_Id = 707,
            @P_Eor_Id = 1

			UPdate capspay.ps_stop_payment_detail set stop_payment_header_id = null
			select * from capspay.ps_stop_payment_header

			UPdate capspay.ps_stop_payment_detail
			SET ps_stop_payment_detail.ps_payment_id =  chk.ps_payment_id
			from capspay.ps_stop_payment_detail det
			join capspay.ps_payment chk
			on det.check_number = chk.check_number
			and chk.payment_type = 'C'
			and chk.is_deleted = 0
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  DECLARE @Stop_Payment_Header_Id BIGINT;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tresult') IS NOT NULL
        DROP TABLE #tresult


		SELECT bank.bank_id, bank.State, bank.Bank_Account, ps.Payee, chk.Check_Number, chk.Amount, ig.pay_date, spd.Stop_Payment_Action_Type, chk.ps_payment_id, eor.Corp_Code
 		INTO #tResult
		FROM capspay.pr_invoice_group ig
		JOIN capspay.ps_pay_sheet ps
		ON ig.invoice_group_id = ps.invoice_group_id
		AND ig.is_deleted = 0
		JOIN capspay.ps_payment chk
		ON ps.pay_sheet_id = chk.pay_sheet_id
		AND ps.is_deleted = 0
		AND chk.is_deleted = 0
		JOIN CapsPay.ps_stop_payment_Detail spd
		ON chk.Check_Number = spd.Check_Number
		AND spd.Stop_Payment_Header_Id IS NULL
		AND spd.is_deleted = 0
		AND chk.Payment_Type = 'C'
		AND (@P_Request_Date IS NULL OR @P_Request_Date = CONVERT(DATE, spd.Request_Date))
		JOIN CapsPay.aa_eor eor
		on eor.eor_id = ig.eor_id
		AND eor.is_deleted = 0
		AND eor.eor_id = @P_Eor_Id
		JOIN CapsPay.aa_bank bank
		on COALESCE(ig.bank_id, chk.bank_id) = bank.bank_id
		AND bank.is_deleted = 0;

	
	INSERT INTO [CapsPay].[Ps_Stop_Payment_Header]
	(Bank_Id, File_Name, Total_Number_Of_Stops, Total_Amount_Of_Stops, Created_On, Created_By, Updated_By, Updated_On, Update_Count, Is_Deleted)
	SELECT 
	#tresult.bank_id, @P_File_Name, COUNT(*) AS Total_Number_Of_Stops, SUM(#tresult.Amount) AS Total_Amount_Of_Stops, GETDATE() AS Created_On,
	@P_User_Id as Created_By, @P_User_Id as Updated_By, GETDATE() AS Updated_On,  0 as Updated_Count, 0 AS Is_deleted
	FROM #tResult
	GROUP BY Bank_Id, Corp_Code;

	SELECT @Stop_Payment_Header_Id = SCOPE_IDENTITY();

	UPDATE CapsPay.Ps_Stop_Payment_Detail
	SET Ps_Stop_Payment_Detail.Stop_Payment_Header_Id = @Stop_Payment_Header_Id
	FROM #tResult r
	JOIN CapsPay.Ps_Stop_Payment_Detail spd
	ON r.ps_payment_id = spd.ps_payment_id
	AND spd.is_deleted = 0

	CREATE TABLE #tOut (id BIGINT IDENTITY, data VARCHAR(MAX));


	INSERT INTO #tOut (data) 
	SELECT SUBSTRING(CONCAT('1', CASE State WHEN 'CA' THEN '355' WHEN 'TX' THEN '101' WHEN 'GA' THEN '172' ELSE '355' END,
	SPACE(3), LEFT(corp_code, 10), SPACE(80)), 1, 17)
	FROM #tResult GROUP BY #tResult.State, corp_code;

	INSERT INTO #tOut (data) 
	SELECT SUBSTRING(CONCAT('2', 
	CASE State WHEN 'CA' THEN '355' WHEN 'TX' THEN '101' WHEN 'GA' THEN '172' ELSE '355' END,
	SPACE(3), 
	RIGHT(CONCAT((CONVERT(VARCHAR(10), #tResult.bank_Account)), SPACE(10)), 10),
	'S',
	SUBSTRING(#tResult.Stop_Payment_Action_Type, 1, 2),
	RIGHT(CONCAT('00000000000', CONVERT(VARCHAR(20), #tResult.Amount)), 11),
	SPACE(8),
	SUBSTRING(CONCAT((CONVERT(VARCHAR(10), #tResult.Check_Number)), SPACE(10)), 1, 10),
	SUBSTRING(CONCAT(#tResult.Payee, SPACE(30)), 1, 21),
	SPACE(3),
	FORMAT(#tResult.pay_date, 'yyyymmdd'),
	SPACE(80)), 1, 80)
	FROM #tResult 

	INSERT INTO #tOut (data) 
	SELECT
	SUBSTRING(
		CONCAT('3', CASE State WHEN 'CA' THEN '355' WHEN 'TX' THEN '101' WHEN 'GA' THEN '172' ELSE '355' END,
		SPACE(3), 
		'9999999999',
		RIGHT(CONCAT('0000000000', CONVERT(VARCHAR(10), COUNT(*))), 10), 
		RIGHT(CONCAT('0000000000', CONVERT(VARCHAR(10), SUM(#tresult.Amount) )), 10), 
		SPACE(45)), 1, 80
	)
	FROM #tResult
	GROUP BY #tResult.State, corp_code;

	SELECT data FROM #tOut ORDER BY id;

END
