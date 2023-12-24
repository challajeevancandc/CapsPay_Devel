

----TKT 11634: Unclaimed Property - Example - Uncashed Checks.xlsx

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[rp_uncashed_checks] @pProductLine varchar(50),
                                    @pClient varchar(50),
									@pInvoiceGroup_from varchar(50),
									@pInvoiceGroup_to varchar(50),
									@pInvoice_from varchar(50),
									@pInvoice_to varchar(50),
									@pSSN_from varchar(50),
									@pSSN_to varchar(50),
									@pCheckNumber_from varchar(50),
									@pCheckNumber_to varchar(50),
									@pBank varchar(50),
									@pInvoiceDate_from varchar(50),
									@pInvoiceDate_to varchar(50),
									@pCheckDate_from varchar(50),
									@pCheckDate_to varchar(50),
									@pShowSSN VARCHAR(50),
									@P_Rpt_Fmt varchar(10),-- Report Format   									                                  
									@pUserId bigint,
									@peor bigint
AS
BEGIN
  SET NOCOUNT ON;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  /*
	USE [Caps_Pay_Payroll_Dev_Redesign]
GO

DECLARE @RC int
DECLARE @pProductLine varchar(50)
DECLARE @pClient_from varchar(50)
DECLARE @pInvoiceGroup_from varchar(50)
DECLARE @pInvoiceGroup_to varchar(50)
DECLARE @pInvoice_from varchar(50)
DECLARE @pInvoice_to varchar(50)
DECLARE @pSSN_from varchar(50)
DECLARE @pSSN_to varchar(50)
DECLARE @pCheckNumber_from varchar(50)
DECLARE @pCheckNumber_to varchar(50)
DECLARE @pBank varchar(50)
DECLARE @pInvoiceDate_from varchar(50)
DECLARE @pInvoiceDate_to varchar(50)
DECLARE @pCheckDate_from varchar(50) ='2021-01-01'
DECLARE @pCheckDate_to varchar(50)='2023-12-06'
DECLARE @pShowSSN VARCHAR(50)='TRUE'
DECLARE @P_Rpt_Fmt varchar(10)								                                  
DECLARE @pUserId bigint
DECLARE @peor bigint=1

--examples:
--exec CapsPay.rp_uncashed_checks NULL,N'13217',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'2023-01-01',N'2023-12-31',N'true',N'CSV',N'38491',N'3'
--exec CapsPay.rp_uncashed_checks NULL,N'14102,14103,15322,11071,12733',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'2023-01-01',N'2023-12-31',N'true',N'CSV',N'38491',N'3'
--exec CapsPay.rp_uncashed_checks NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'2021-01-01',N'2023-12-06',N'true',N'CSV',N'38491',N'1'

EXECUTE @RC = [CapsPay].[rp_uncashed_checks] 
 @pProductLine
,@pClient
,@pInvoiceGroup_from
,@pInvoiceGroup_to
,@pInvoice_from
,@pInvoice_to
,@pSSN_from
,@pSSN_to
,@pCheckNumber_from
,@pCheckNumber_to
,@pBank
,@pInvoiceDate_from
,@pInvoiceDate_to
,@pCheckDate_from
,@pCheckDate_to
,@pShowSSN
,@P_Rpt_Fmt							                                  
,@pUserId
,@peor
GO

	*/

  --declare @peor BIGINT = 1
  --declare @pUserId BIGINT =707

  DECLARE @V_Param_Str varchar(8000);
  DECLARE @V_Username varchar(100);
  DECLARE @V_Eor_Name varchar(45);
  DECLARE @V_Logo_Path varchar(200);
  DECLARE @SQL nvarchar(max);
  DECLARE @Field_Delimiter varchar(2) = ',';

  IF ISNULL(CONVERT(varchar, @peor), '') = '57' -- running from dev IDE, not Application
  BEGIN
    SET @peor = '1'; -- set to 57 when finished Dev - used for faster 'Database Verify'    
    SET @pProductLine = NULL;
    SET @pClient = NULL;
    SET @pInvoiceGroup_from = NULL;
    SET @pInvoiceGroup_to = NULL;
    SET @pInvoice_from = NULL;
    SET @pInvoice_to = NULL;
    SET @pSSN_from = NULL;
    SET @pSSN_to = NULL;
    SET @pCheckNumber_from = NULL;
    SET @pCheckNumber_to = NULL;
    SET @pBank = NULL;
    --SET @pBank_to = NULL;
    --SET @pInvoiceDate_from = '2013-09-01';
    --SET @pInvoiceDate_to = '2013-09-30';
    SET @pCheckDate_from = NULL;
    SET @pCheckDate_to = NULL;
    --SET @pShowAdjustment = 1; -- include
    --SET @pAggregateBy = 'Detail';
    --SET @pInvoiceState = 1;
    SET @pUserId = 1799;
  --    SET @pPrintParams = 1;
  END;

  --Handling empty string and zeoroes
  IF @pProductLine = ''
    SET @pProductLine = NULL;
  IF @pClient = ''
    SET @pClient = NULL;
  IF @pInvoiceGroup_from = ''
    SET @pInvoiceGroup_from = NULL;
  IF @pInvoiceGroup_to = ''
    SET @pInvoiceGroup_to = NULL;
  IF @pInvoice_from = ''
    SET @pInvoice_from = NULL;
  IF @pInvoice_to = ''
    SET @pInvoice_to = NULL;
  IF @pSSN_from = ''
    SET @pSSN_from = NULL;
  IF @pSSN_to = ''
    SET @pSSN_to = NULL;
  IF @pCheckNumber_from = ''
    SET @pCheckNumber_from = NULL;
  IF @pCheckNumber_to = ''
    SET @pCheckNumber_to = NULL;
  IF @pBank = ''
    SET @pBank = NULL;
  --IF @pInvoiceDate_from = ''
  --    SET @pInvoiceDate_from = NULL;
  --IF @pInvoiceDate_to = ''
  --    SET @pInvoiceDate_to = NULL;
  IF @pCheckDate_from = ''
    SET @pCheckDate_from = NULL;
  IF @pCheckDate_to = ''
    SET @pCheckDate_to = NULL;
  --IF @pCheckType = ''
  --  SET @pCheckType = NULL;

  --Handling empty to parameter
  IF @pInvoiceGroup_to IS NULL
    SET @pInvoiceGroup_to = @pInvoiceGroup_from
  IF @pInvoice_to IS NULL
    SET @pInvoice_to = @pInvoice_from
  IF @pSSN_to IS NULL
    SET @pSSN_to = @pSSN_from
  IF @pCheckNumber_to IS NULL
    SET @pCheckNumber_to = @pCheckNumber_from

  --  Variables/Temp tables 
  -- cleanup
  IF OBJECT_ID('tempdb..#tresult') IS NOT NULL
    DROP TABLE #tresult;

  IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
    DROP TABLE #tmpkeys;

  IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
    DROP TABLE #tmpbatches;

  IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
    DROP TABLE #tmpscrchk;

  IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
    DROP TABLE #tresult;

  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
    DROP TABLE #tmp_client_id;

  IF OBJECT_ID('tempdb..#tmp_product_line_id') IS NOT NULL
    DROP TABLE #tmp_product_line_id;

  IF OBJECT_ID('tempdb..#Payment') IS NOT NULL
    DROP TABLE #Payment

  SET @V_Username = (SELECT
						CONCAT(ISNULL(Usr.first_name, ''), ' ',
						ISNULL(Usr.last_name, ''))
					  FROM Capspay.Sys_Security_User usr
					  WHERE Usr.security_user_id = @pUserId);

  SET @V_Eor_Name = (SELECT
						corp_name
					  FROM Capspay.Aa_Eor
					  WHERE eor_id = @peor
					  AND is_deleted = 0);

  SET @V_Logo_Path = (SELECT
						ISNULL(RTRIM(LTRIM(logo_path)), '')
					  FROM Capspay.Aa_Eor
					  WHERE eor_id = @peor
					  AND is_deleted = 0);


  CREATE TABLE #tmp_product_line_id (
    product_line_id int
  );

  SET @Sql = 'INSERT INTO #tmp_product_line_id Select '
  + REPLACE(@pProductLine, ',', ' UNION ALL Select ');

  EXEC sp_executesql @Sql;

  
  CREATE TABLE #tmp_client_id ( client_id INT );

  SET @Sql = 'INSERT INTO #tmp_client_id Select '
  + REPLACE(@pClient, ',', ' UNION ALL Select ');

  EXEC sp_executesql @Sql;


  IF @peor IS NULL -- Crystal Verify
  BEGIN
    SELECT
      *
    FROM #tresult;

    RETURN;
  END;


  --IF @pShowAdjustment IS NULL
  --    SET @pShowAdjustment = 1; -- include
  --IF @pAggregateBy IS NULL
  --    SET @pAggregateBy = 'Detail';

  --IF @pInvoiceState IS NULL
  --    SET @pInvoiceState = 0; -- sent to AM
  --  -----------------------------------
  --  Parameter/criteria string
  --  -----------------------------------
  SET @V_Param_Str = '';

  IF @pInvoiceGroup_from IS NOT NULL
  BEGIN
    SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice Group: ',
    CONVERT(varchar, @pInvoiceGroup_from));

    IF @pInvoiceGroup_to IS NOT NULL
      AND @pInvoiceGroup_to != @pInvoiceGroup_from
      SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
      CONVERT(varchar, @pInvoiceGroup_to),
      ';    ');
    ELSE
      SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
  END;

  IF @pInvoice_from IS NOT NULL
  BEGIN
    SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice: ',
    CONVERT(varchar, @pInvoice_from));

    IF @pInvoice_to IS NOT NULL
      AND @pInvoice_to != @pInvoice_from
      SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
      CONVERT(varchar, @pInvoice_to),
      ';    ');
    ELSE
      SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
  END;

  IF @pSSN_from IS NOT NULL
  BEGIN
    SET @V_Param_Str = CONCAT(@V_Param_Str, 'SSN: ', @pSSN_from);

    IF @pSSN_to IS NOT NULL
      AND @pSSN_to != @pSSN_from
      SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ', @pSSN_to,
      ';    ');
    ELSE
      SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
  END;

  IF @pCheckNumber_from IS NOT NULL
  BEGIN
    SET @V_Param_Str = CONCAT(@V_Param_Str, 'Check Number: ',
    CONVERT(varchar, @pCheckNumber_from));

    IF @pCheckNumber_to IS NOT NULL
      AND @pCheckNumber_to != @pCheckNumber_from
      SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
      CONVERT(varchar, @pCheckNumber_to));
    ELSE
      SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
  END;

  IF @pBank IS NOT NULL
  BEGIN
    SET @V_Param_Str = CONCAT(@V_Param_Str, 'Bank: ',
    CONVERT(varchar, @pBank));
  END;

  IF @pCheckDate_from IS NOT NULL
  BEGIN
    SET @V_Param_Str = CONCAT(@V_Param_Str, 'Check Date: ',
    CAST(FORMAT(CONVERT(date, @pCheckDate_from),
    'MM/dd/yyyy') AS varchar));

    IF @pCheckDate_to IS NOT NULL
      AND @pCheckDate_to != @pCheckDate_from
      SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
      CAST(FORMAT(CONVERT(date, @pCheckDate_to),
      'MM/dd/yyyy') AS varchar),
      ';    ');
    ELSE
      SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
  END;

  SET @V_Username = (SELECT
    CONCAT(ISNULL(usr.first_name, ''), ' ',
    ISNULL(usr.last_name, ''))
  FROM CapsPay.Sys_Security_User usr
  WHERE usr.Security_User_Id = @pUserId);
  SET @V_Eor_Name = (SELECT
    corp_name
  FROM CapsPay.Aa_Eor
  WHERE eor_id = @peor
  AND is_deleted = 0);
  SET @V_Logo_Path = (SELECT
    ISNULL(logo_path, '')
  FROM CapsPay.Aa_Eor
  WHERE Eor_Id = @peor
  AND is_deleted = 0);


  --  ---------------------
  --  Grab the keys
  --  ---------------------
  CREATE TABLE #tmpkeys (
    pay_sheet_id varchar(100),
    --check_number VARCHAR(100),
    --expense_check_number VARCHAR(100),
    --is_sep_expense SMALLINT,
    Invoice_Group_Id int,
    Client_Id int,
    Bank_Id int,
    payment_type varchar(10),
    check_number bigint
  -- PRIMARY KEY(pay_sheet_id)
  );


  INSERT #tmpkeys
    SELECT DISTINCT
      ps.Pay_sheet_id,
      ig.Invoice_Group_Id,
      ig.Client_Id,
      ig.Bank_Id,
      payment_type,
     pay.Check_number
    FROM Capspay.Pr_Invoice_Group ig
    INNER JOIN Capspay.Pr_Invoice inv
      ON ig.invoice_group_id = inv.invoice_group_id
      AND inv.is_deleted = 0
      AND ig.is_deleted = 0
    INNER JOIN Capspay.Pa_Batch pb
      ON inv.invoice_id = pb.invoice_id
      AND pb.is_deleted = 0
    INNER JOIN Capspay.Cl_Project proj
      ON pb.project_id = proj.project_id
      AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cl
      ON proj.client_id = cl.client_id
      AND cl.is_deleted = 0
    LEFT JOIN Capspay.Ax_Product_Line prod_line
      ON cl.product_line_id = prod_line.product_line_id
      AND prod_line.is_deleted = 0
    INNER JOIN Capspay.Tc_Timecard_Header tch
      ON pb.batch_id = tch.batch_id
      AND tch.is_deleted = 0
    INNER JOIN Capspay.Ps_Pay_Sheet ps
      ON tch.pay_sheet_id = ps.Pay_sheet_id
      AND ps.Is_deleted = 0
    INNER JOIN Capspay.Ps_Payment pay
      ON pay.pay_sheet_id = ps.Pay_sheet_id
      AND pay.Is_deleted = 0
    INNER JOIN Capspay.Eo_Eor_Employee emp
      ON ps.Eor_employee_id = emp.Eor_employee_id
    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
      ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
      AND emp_m.Is_Deleted = 0
    LEFT JOIN Capspay.Aa_Bank bank
      ON ig.bank_id = bank.bank_id
      AND bank.is_deleted = 0
    WHERE ig.Is_Sent_To_Accounting = 1
	AND pay.Payment_Type = 'C'
	AND pay.Cleared_Datetime IS NULL
	AND pay.Is_Sent_To_Bank = 1
    AND ig.Eor_Id = @peor
    AND (@pCheckDate_from IS NULL
			OR ( ps.Pay_date >= @pCheckDate_from
				 AND ps.Pay_date <= @pCheckDate_to
				)
		)
    AND (@pSSN_from IS NULL
			OR (emp_m.Ssn >= @pSSN_from
				AND emp_m.Ssn <= @pSSN_to
				)
		)
    AND (@pInvoiceDate_from IS NULL
			OR (ig.pay_date >= @pInvoiceDate_from
				AND ig.pay_date <= @pInvoiceDate_to
				)
		)
    AND (@pInvoiceGroup_from IS NULL
			OR (ig.invoice_group_id >= @pInvoiceGroup_from
				AND ig.invoice_group_id <= @pInvoiceGroup_to
				)
		)
    AND (@pInvoice_from IS NULL
			OR (inv.invoice_num >= @pInvoice_from
				AND inv.invoice_num <= @pInvoice_to
				)
		)
    AND (@pBank IS NULL
			OR (bank.Bank_Id = @pBank)
		)
	AND (@pProductLine IS NULL
			OR (prod_line.product_line_id IN (	SELECT product_line_id
												FROM #tmp_product_line_id)
			)
		)
     AND ( @pClient IS NULL
            OR ( cl.client_id IN ( SELECT client_id
                                   FROM   #tmp_client_id ) )
        )
    AND (@pCheckNumber_from IS NULL
			OR (ps.Check_number >= @pCheckNumber_from
				AND ps.Check_number <= @pCheckNumber_to
				)
		)
  --  AND (@pCheckType IS NULL
		--	OR (@pCheckType = 'All')
		--	OR (pay.payment_type = CASE WHEN @pCheckType = 'Check' Then 'C' ELSE 'D' END
		--	)
		--)
    GROUP BY ps.Pay_sheet_id,
             ig.Invoice_Group_Id,
             ig.Client_Id,
             ig.Bank_Id,
             pay.payment_type,
             pay.Check_number


  CREATE TABLE #Payment (
    Ps_Payment_Id bigint,
    Pay_Sheet_Id bigint,
    Bank_Id bigint,
    Payment_Type varchar(1),
    Payment_Status varchar(1),
	Stop_Payment_Status_Id int,
    Amount decimal(18, 2),
    Check_Number bigint,
    Created_On datetime,
    Cleared_Datetime datetime,
    Eor_Employee_Id bigint,
    Client_Id bigint,
    Project_Employee_Id bigint,
    Eor_Employee_Address_Mail_Id bigint,
    Eor_Employee_Address_Res_Id bigint,
    Last_Name varchar(200),
    First_Name varchar(200),
    Payee varchar(600),
    Employee_Type_Id bigint,
    ssn varchar(10),
    Eor_Loan_Out_Corp_Id bigint
  )

  INSERT INTO #Payment (Ps_Payment_Id,
  Pay_Sheet_Id,
  Bank_Id,
  Payment_Type,
  Payment_Status,
  Stop_Payment_Status_Id,
  Amount,
  Check_Number,
  Created_On,
  Cleared_Datetime,
  Eor_Employee_Id,
  Client_Id,
  Project_Employee_Id,
  Eor_Employee_Address_Mail_Id,
  Eor_Employee_Address_Res_Id,
  Last_Name,
  First_Name,
  Payee,
  Employee_Type_Id,
  ssn,
  Eor_Loan_Out_Corp_Id)
    SELECT
      pay.Ps_Payment_Id,
      pay.Pay_Sheet_Id,
      COALESCE(ig.bank_id, pay.Bank_Id),
      pay.Payment_Type,
      pay.Payment_Status,
	  pay.Stop_Payment_Status_Id,
      pay.Amount,
      pay.Check_Number,
      pay.Created_On,
      pay.Cleared_Datetime,
      ps.Eor_Employee_Id,
      ig.Client_Id,
      ps.Project_Employee_Id,
      ps.Eor_Employee_Address_Mail_Id,
      ps.Eor_Employee_Address_Res_Id,
      ps.Last_Name,
      ps.First_Name,
      ps.Payee,
      ps.Employee_Type_Id,
      ps.Ssn,
      ps.Eor_Loan_Out_Corp_Id
    FROM #tmpkeys ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
      ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
	  AND ig.pay_sheet_id = ps.Pay_Sheet_Id
	  AND ig.check_number = ps.Check_Number
    INNER JOIN CapsPay.Ps_Payment pay WITH (NOLOCK)
      ON ps.Pay_Sheet_Id = pay.Pay_Sheet_Id
	  AND ps.Check_Number = pay.Check_Number
    WHERE pay.Payment_Type = 'C'
    AND pay.Cleared_Datetime IS NULL
	AND pay.Is_Sent_To_Bank = 1
    AND pay.Is_Deleted = 0
    AND ps.Is_Deleted = 0
  --and ig.Is_Deleted = 0
  --and ig.Is_Sent_To_Accounting = 1

  --select * from #Payment order by Pay_Sheet_Id

  CREATE TABLE #tresult (
    id int IDENTITY,
    BankCode varchar(100),
    Check_Number varchar(100),
    CheckSequence varchar(100),
    Amount varchar(100),
    Created_On varchar(100),
    Cleared_Datetime varchar(100),
    ClearStatus varchar(100),
    DirectDeposit varchar(100),
    Cashable varchar(100),
    SSN varchar(100),
    TaxId varchar(100),
    Name varchar(900),
    HomeState varchar(500),
    HomeCountry varchar(500),
    Address1 varchar(900),
    Address2 varchar(900),
    City varchar(700),
    State varchar(100),
	Zip_Code varchar(30)
  );

   
  INSERT INTO #tresult
    SELECT
      'BankCode',
      'Check_Number',
      'CheckSequence',
      'Amount',
      'Created_On',
      'Cleared_Datetime',
      'ClearStatus',
      'DirectDeposit',
      'Cashable',
      'SSN',
      'TaxId',
      'Name',
      'HomeState',
      'HomeCountry',
      'Address1',
      'Address2',
      'City',
      'State',
	  'Zip_code'

  INSERT INTO #tresult
    SELECT
      bnk.Bank_no AS BankCode,
      pay.Check_Number,
      pay.Ps_Payment_Id AS CheckSequence,
      pay.Amount,
       FORMAT(pay.Created_On , 'MM/dd/yyyy') ,
      ISNULL(CONVERT(varchar(10), CAST(pay.Cleared_Datetime AS date), 101), '') AS Cleared_Datetime,
      CASE
        WHEN pay.Cleared_Datetime IS NULL THEN 'N'
        ELSE 'Y'
      END AS ClearStatus,
      CASE
        WHEN pay.Payment_Type = 'C' THEN 'N'
        ELSE 'Y'
      END AS DirectDeposit,
      CASE
        WHEN ISNULL(pay.Payment_Type, '') = 'C' AND pay.Payment_Status <> 'V' AND pay.Stop_Payment_Status_Id <> 3 THEN 'Y'  -- cashable if not stopped or voided
        ELSE 'N'
      END AS Cashable,
      CASE
        WHEN ISNULL(pay.SSN, '') != '' THEN CASE WHEN ltrim(rtrim(upper(@pShowSSN))) ='TRUE' THEN pay.SSN ELSE'XXX-XX-' + RIGHT(pay.SSN, 4) END
        ELSE ''
      END AS SSN,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL THEN corp.Fed_Id
        ELSE ''
      END AS TaxId,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL THEN pay.Payee
        ELSE CASE
            WHEN CONCAT(pay.Last_Name, ', ', pay.First_Name) = ', ' THEN ''
            ELSE CONCAT(pay.Last_Name, ', ', pay.First_Name)
          END
      END AS Name,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.State
        ELSE addr.State
      END
      AS HomeState,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.Country
        ELSE addr.Country
      END AS HomeCountry,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.Addr_Line_1
        ELSE addr.Addr_Line_1
      END AS Address1,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.Addr_Line_2
        ELSE addr.Addr_Line_2
      END AS Address2,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.City
        ELSE addr.City
      END AS City,
      CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.State
        ELSE addr.State
      END AS State,
	    CASE
        WHEN pay.Eor_Loan_Out_Corp_Id IS NOT NULL AND
          corp.Is_Same_As_Permanent_Address = 1 THEN corp.Zip
        ELSE addr.Zip
      END AS Zip_Code
    FROM #Payment pay WITH (NOLOCK)
    JOIN CapsPay.Aa_Bank bnk WITH (NOLOCK)
      ON bnk.Bank_Id = pay.Bank_Id
      AND bnk.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp WITH (NOLOCK)
      ON corp.Eor_Loan_Out_Corp_Id = pay.Eor_Loan_Out_Corp_Id
      AND corp.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee_Address addr WITH (NOLOCK)
      ON pay.Eor_Employee_Address_Res_Id = addr.Eor_Employee_Address_Id
      AND addr.Is_Deleted = 0

  SELECT
    CONCAT(
    BankCode, @Field_Delimiter,
    Check_Number, @Field_Delimiter,
    CheckSequence, @Field_Delimiter,
    Amount, @Field_Delimiter,
    Created_On, @Field_Delimiter,
    Cleared_Datetime, @Field_Delimiter,
    ClearStatus, @Field_Delimiter,
    DirectDeposit, @Field_Delimiter,
    Cashable, @Field_Delimiter,
    SSN, @Field_Delimiter,
    TaxId, @Field_Delimiter,
    replace(Name,@Field_Delimiter,''), @Field_Delimiter,
    replace(HomeState,@Field_Delimiter,''), @Field_Delimiter,
    replace(HomeCountry,@Field_Delimiter,''), @Field_Delimiter,
    replace(Address1,@Field_Delimiter,''), @Field_Delimiter,
    replace(Address2,@Field_Delimiter,''), @Field_Delimiter,
    replace(City,@Field_Delimiter,''), @Field_Delimiter,
	replace(State,@Field_Delimiter,''), @Field_Delimiter,
    Zip_Code)
  FROM #tresult
  ORDER BY id;

  -- cleanup
  IF OBJECT_ID('tempdb..#tresult') IS NOT NULL
    DROP TABLE #tresult;

  IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
    DROP TABLE #tmpkeys;

  IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
    DROP TABLE #tmpbatches;

  IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
    DROP TABLE #tmpscrchk;

  IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
    DROP TABLE #tresult;

  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
    DROP TABLE #tmp_client_id;

  IF OBJECT_ID('tempdb..#tmp_product_line_id') IS NOT NULL
    DROP TABLE #tmp_product_line_id;

  IF OBJECT_ID('tempdb..#Payment') IS NOT NULL
    DROP TABLE #Payment

END