CREATE PROCEDURE [CapsPay].[rp_1099_export] 
(
 
													  @P_Eor_Id      VARCHAR(50) = 3,
                                                      @P_Client_Id   VARCHAR(MAX) = NULL,
                                                      @P_Project_Id  VARCHAR(MAX) = NULL,
													  @P_Pay_Type_Id VARCHAR(MAX) = NULL,
                                                      @P_Ssn_From    VARCHAR(12) = '000000000',
                                                      @P_Ssn_To      VARCHAR(12) = '999999999',
                                                      @P_Year        CHAR(4) = NULL,
                                                      @P_Rpt_Fmt     VARCHAR(50) = 'PDF',
                                                      @P_User_Id     VARCHAR(50) = 707,
                                                      @P_Is_Reissued VARCHAR(10) = '1',
                                                      @P_Is_Static   VARCHAR(10) = '0'
)
AS
BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  DECLARE @sql NVARCHAR(MAX), @p_separator NVARCHAR(20);
      DECLARE
        @Ppaydate_From DATETIME = '2022-01-01 00:00:00',
        @Ppaydate_To   DATETIME = '2022-12-31 23:59:59';

		IF @P_Year IS NULL
			SET @P_Year = CONVERT(CHAR(4), YEAR(GETDATE()))

		IF @P_Year IS NOT NULL
		BEGIN
			SET @pPayDate_From = CONCAT(@P_Year,'-', '01', '-', '01 00:00:00');
			SET @pPayDate_To = CONCAT(@P_Year,'-', '12', '-', '31 23:59:59')
		END
	  
	  IF @P_Rpt_Fmt = 'CSV'
		SET @p_separator = ',';
	  ELSE IF @P_Rpt_Fmt = 'TXT'
		SET @p_separator = CHAR(9);
	  /*

DECLARE @RC int
DECLARE @P_Eor_Id varchar(50) = '1'
DECLARE @P_Client_Id varchar(max)
DECLARE @P_Project_Id varchar(max)
DECLARE @P_Pay_Type_Id varchar(max)
DECLARE @P_Ssn_From varchar(12) = '000000000'
DECLARE @P_Ssn_To varchar(12) = '999999999'
DECLARE @P_Year char(4) = '2022'
DECLARE @P_Rpt_Fmt varchar(50) = 'CSV'
DECLARE @P_User_Id varchar(50) = '707'
DECLARE @P_Is_Reissued varchar(10)
DECLARE @P_Is_Static varchar(10)

EXECUTE @RC = [CapsPay].[rp_1099_export] 
   @P_Eor_Id
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Pay_Type_Id
  ,@P_Ssn_From
  ,@P_Ssn_To
  ,@P_Year
  ,@P_Rpt_Fmt
  ,@P_User_Id
  ,@P_Is_Reissued
  ,@P_Is_Static
GO

	  */
      CREATE TABLE #tmp_keys
        (
           eor_id          INT,
           timecard_header_id    INT,
           client_id       INT,
           project_id      INT,
           eor_employee_id INT,
           ssn            VARCHAR(12),
           tax_year       INT,
		   box_1_amount	   DECIMAL(18, 2)
        );

	  CREATE INDEX idx_tmp_keys ON #tmp_keys (eor_id, timecard_header_id, eor_employee_id);

      CREATE TABLE #tmp_agg
        (
           eor_id          INT,
           timecard_header_id    INT,
           client_id       INT,
           project_id      INT,
           eor_employee_id INT,
           ssn            VARCHAR(12),
           tax_year       INT,
		   box_1_amount	   DECIMAL(18, 2),
		   state_income_1  DECIMAL(18, 2),
		   state_2  varchar(20),
		   state_tax_2 decimal(18, 2),
		   state_income_2 decimal(18, 2),
		   special varchar(20),
		   tin_notice varchar(20)
        );

	  CREATE INDEX idx_tmp_agg ON #tmp_agg (eor_id, timecard_header_id, eor_employee_id);

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF OBJECT_ID('tempdb..#tmp_eor_employee_id') IS NOT NULL
        DROP TABLE #tmp_eor_employee_id;

      CREATE TABLE #tmp_eor_employee_id
        (
           eor_employee_id INT
        );

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_id') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_id;

      CREATE TABLE #tmp_pay_sheet_id
        (
           pay_sheet_id INT
        );


      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross;

		CREATE TABLE #tmp_gross (
		eor_id INT,
	    eor_employee_id BIGINT,
		box_1 DECIMAL(18, 2),
		id BIGINT,
		source VARCHAR(100)
		);



      IF OBJECT_ID('tempdb..#tmp_pay_type_id') IS NOT NULL
        DROP TABLE #tmp_pay_type_id;

      CREATE TABLE #tmp_pay_type_id
        (
           pay_type_id INT
        );

      SET @Sql='INSERT INTO #tmp_pay_type_id Select '
               + REPLACE(@P_Pay_Type_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql @Sql
	  -- SELECT * FROM capspay.pr_pay_type WHERE description like '%rent%' AND is_deleted = 0;
	  IF @P_Pay_Type_Id IS NULL
			INSERT INTO #tmp_pay_type_id SELECT pay_type_id FROM capspay.pr_pay_type WHERE pay_type = '71' AND is_deleted = 0;
  
      INSERT INTO #tmp_keys
                  (eor_id,
                   timecard_header_id,
                   client_id,
                   project_id,
                   eor_employee_id,
                   ssn,
                   tax_year,
				   box_1_amount)
      SELECT     ig.eor_id,
                 tch.timecard_header_id,
                 cli.client_id AS Client_Id,
                 ba.project_id AS Project_Id,
                 tch.eor_employee_id,
                 ps.ssn,
                 YEAR(ps.pay_date) AS tax_year,
				 tcg.G_Gross
      FROM       Capspay.Pr_Invoice_Group ig (NOLOCK)
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ba  (NOLOCK) 
										ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
                                        AND ig.is_deleted = 0
                                        AND (@P_Eor_Id is null or ig.eor_id = @P_Eor_Id)
                                        AND ig.is_sent_to_accounting = 1
                                        AND ig.is_finalized = 1
      INNER JOIN Capspay.Cl_project proj  (NOLOCK) 
									ON ba.project_id = proj.project_id
                                           AND proj.is_deleted = 0
										   AND (@P_Project_Id IS NULL OR ba.project_id in (SELECT project_id FROM #tmp_project_id))
      INNER JOIN Capspay.Cl_client cli  (NOLOCK) 
											ON cli.client_id = proj.client_id
                                           AND cli.is_deleted = 0
										   AND (@P_Client_Id IS NULL OR proj.client_id in (SELECT client_id FROM #tmp_client_id))
	  INNER JOIN Capspay.tc_timecard_header tch  (NOLOCK) 
		on ba.batch_id = tch.batch_id
		AND tch.is_deleted = 0
	  INNER JOIN Capspay.tc_timecard_gross tcg (NOLOCK)
		ON tch.timecard_header_id = tcg.timecard_header_id
			AND tcg.is_deleted = 0
	  INNER JOIN #tmp_pay_type_id (NOLOCK)
			ON tcg.pay_type_id = #tmp_pay_type_id.pay_type_id
			AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps  (NOLOCK) 
		ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
											AND ps.pay_date BETWEEN @pPayDate_From and @pPayDate_To
											and (@P_Ssn_From IS NULL OR (ps.ssn between @P_SSN_from AND @P_SSN_TO))
		union all
      SELECT     ig.eor_id,
                 tch.timecard_header_id,
                 cli.client_id AS Client_Id,
                 ba.project_id AS Project_Id,
                 tch.eor_employee_id,
                 ps.ssn,
                 YEAR(ps.pay_date) AS tax_year,
				 tcg.[Expense_Amount] AS box_1_amount
      FROM       Capspay.Pr_Invoice_Group ig (NOLOCK)
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ba  (NOLOCK) 
										ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
                                        AND ig.is_deleted = 0
                                        AND (@P_Eor_Id is null or ig.eor_id = @P_Eor_Id)
                                        AND ig.is_sent_to_accounting = 1
                                        AND ig.is_finalized = 1
      INNER JOIN Capspay.Cl_project proj  (NOLOCK) 
									ON ba.project_id = proj.project_id
                                           AND proj.is_deleted = 0
										   AND (@P_Project_Id IS NULL OR ba.project_id in (SELECT project_id FROM #tmp_project_id))
      INNER JOIN Capspay.Cl_client cli  (NOLOCK) 
											ON cli.client_id = proj.client_id
                                           AND cli.is_deleted = 0
										   AND (@P_Client_Id IS NULL OR proj.client_id in (SELECT client_id FROM #tmp_client_id))
	  INNER JOIN Capspay.tc_timecard_header tch  (NOLOCK) 
		on ba.batch_id = tch.batch_id
		AND tch.is_deleted = 0
	  INNER JOIN Capspay.tc_expense tcg (NOLOCK)
		ON tch.timecard_header_id = tcg.timecard_header_id
			AND tcg.is_deleted = 0
	  INNER JOIN #tmp_pay_type_id (NOLOCK)
			ON tcg.pay_type_id = #tmp_pay_type_id.pay_type_id
			AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps  (NOLOCK) 
		ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
											AND ps.pay_date BETWEEN @pPayDate_From and @pPayDate_To
											and (@P_Ssn_From IS NULL OR (ps.ssn between @P_SSN_from AND @P_SSN_TO))
	  UNION ALL
      SELECT     ig.eor_id,
                 tch.timecard_header_id,
                 cli.client_id AS Client_Id,
                 ba.project_id AS Project_Id,
                 tch.eor_employee_id,
                 ps.ssn,
                 YEAR(ps.pay_date) AS tax_year,
				 tcg.[Other_Pay_Total_Gross] AS box_1_amount
      FROM       Capspay.Pr_Invoice_Group ig (NOLOCK)
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ba  (NOLOCK) 
										ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
                                        AND ig.is_deleted = 0
                                        AND (@P_Eor_Id is null or ig.eor_id = @P_Eor_Id)
                                        AND ig.is_sent_to_accounting = 1
                                        AND ig.is_finalized = 1
      INNER JOIN Capspay.Cl_project proj  (NOLOCK) 
									ON ba.project_id = proj.project_id
                                           AND proj.is_deleted = 0
										   AND (@P_Project_Id IS NULL OR ba.project_id in (SELECT project_id FROM #tmp_project_id))
      INNER JOIN Capspay.Cl_client cli  (NOLOCK) 
											ON cli.client_id = proj.client_id
                                           AND cli.is_deleted = 0
										   AND (@P_Client_Id IS NULL OR proj.client_id in (SELECT client_id FROM #tmp_client_id))
	  INNER JOIN Capspay.tc_timecard_header tch  (NOLOCK) 
		on ba.batch_id = tch.batch_id
		AND tch.is_deleted = 0
	  INNER JOIN Capspay.Tc_Other_Pay tcg (NOLOCK)
		ON tch.timecard_header_id = tcg.timecard_header_id
			AND tcg.is_deleted = 0
	  INNER JOIN #tmp_pay_type_id (NOLOCK)
			ON tcg.pay_type_id = #tmp_pay_type_id.pay_type_id
			AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps  (NOLOCK) 
		ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
											AND ps.pay_date BETWEEN @pPayDate_From and @pPayDate_To
											and (@P_Ssn_From IS NULL OR (ps.ssn between @P_SSN_from AND @P_SSN_TO));

  --    INNER JOIN Capspay.Eo_Eor_Employee ee  (NOLOCK) 
		--ON ps.eor_employee_id = ee.eor_employee_id
  --                                             AND ee.is_deleted = 0
  --    INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master  (NOLOCK) 
		--ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
  --                                                            AND emp_master.is_deleted = 0
  --    INNER JOIN Capspay.Aa_Employee_Type et  (NOLOCK) 
		--ON et.employee_type_id = ps.employee_type_id
--                                                AND et.is_deleted = 0
      --WHERE      (@P_Eor_Id IS NULL OR ig.eor_id = @P_Eor_Id)
      --           AND ig.is_finalized = 1
      --           AND ig.is_sent_to_accounting = 1
      --           AND YEAR(ps.pay_date) = @P_Year
      --           -- AND et.employee_type NOT LIKE '%CORP%'
      --           AND (@P_Ssn_From IS NULL
      --                 OR (ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
  --    GROUP      BY
  --      ig.eor_id,
		--cli.client_id,
		--ba.project_id,
  --      tch.timecard_header_id,
  --      ee.eor_employee_id,
  --      emp_master.ssn,
  --      YEAR(ps.pay_date);


/* gross */
/*
INSERT INTO #tmp_gross (eor_id, eor_employee_id, box_1, id, source)
SELECT 
ee.eor_id,
ee.eor_employee_id, 
tce.G_Gross AS box_1,
tce.timecard_gross_id as id,
'tc_timecard_gross' as source
FROM #tmp_keys (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Gross tce (NOLOCK)
	ON #tmp_keys.timecard_header_id = tce.timecard_header_id
INNER JOIN CapsPay.Pr_Pay_Type pt  (NOLOCK) ON pt.Pay_Type_Id = tce.Pay_Type_Id
	AND pt.is_deleted = 0
INNER JOIN Capspay.eo_eor_employee ee (NOLOCK) ON #tmp_keys.eor_employee_id = ee.eor_employee_id
	and ee.is_deleted = 0
WHERE tce.Is_Deleted = 0 
	AND pt.Is_Deleted = 0 
and pt.pay_type = '71'
union all
/* expense */
SELECT 
ee.eor_id,
ee.eor_employee_id, 
tce.expense_amount AS box_1,
tce.timecard_expense_id as id,
'tc_timecard_expense' as source
FROM #tmp_keys (NOLOCK)
INNER JOIN CapsPay.Tc_Expense tce (NOLOCK)
	ON #tmp_keys.timecard_header_id = tce.timecard_header_id
	AND tce.is_deleted = 0
INNER JOIN CapsPay.Pr_Pay_Type pt  (NOLOCK) ON pt.Pay_Type_Id = tce.Pay_Type_Id
	AND pt.is_deleted = 0
INNER JOIN Capspay.eo_eor_employee ee (NOLOCK) ON #tmp_keys.eor_employee_id = ee.eor_employee_id
	and ee.is_deleted = 0
INNER JOIN Capspay.aa_employee_type et (NOLOCK) ON ee.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
WHERE tce.Is_Deleted = 0 
	AND pt.Is_Deleted = 0 
and pt.pay_type = '71'
UNION ALL
/* other pay */
SELECT 
ee.eor_id,
ee.eor_employee_id, 
tce.[Other_Pay_Total_Gross] AS box_1,
tce.timecard_other_pay_id as id,
'tc_timecard_other_pay' as source
FROM #tmp_keys 
JOIN CapsPay.Tc_Other_Pay tce (NOLOCK)
	ON #tmp_keys.timecard_header_id = tce.timecard_header_id
		AND tce.is_deleted = 0
INNER JOIN CapsPay.Pr_Pay_Type pt  (NOLOCK) ON pt.Pay_Type_Id = tce.Pay_Type_Id
	AND pt.is_deleted = 0
INNER JOIN Capspay.eo_eor_employee ee (NOLOCK) ON #tmp_keys.eor_employee_id = ee.eor_employee_id
	and ee.is_deleted = 0
INNER JOIN Capspay.aa_employee_type et (NOLOCK) ON ee.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
WHERE tce.Is_Deleted = 0 
	AND pt.Is_Deleted = 0 
*/


-- select * from #tmp_keys order by timecard_header_id;


           INSERT INTO #tmp_agg
		   (
		   eor_id,
           timecard_header_id,
           client_id,
           project_id,
           eor_employee_id,
           ssn,
           tax_year,
		   box_1_amount)
		   SELECT eor_id,
           MIN(timecard_header_id) AS timecard_header_id,
           MIN(client_id) AS client_id,
           MIN(project_id) AS project_id,
           eor_employee_id,
           ssn,
           tax_year,
		   SUM(box_1_amount) AS box_1_amount
		   FROM #tmp_keys
		   GROUP BY eor_id, eor_employee_id, ssn, tax_year
		   HAVING SUM(box_1_amount) >= 600;

			IF @P_Rpt_Fmt IN ('CSV', 'TXT')
			BEGIN
			SELECT TOP 1 'Payee_Taxpayer_Id',
			@p_separator,
			'tin_type',
			@p_separator,
			'corrected_ind',
			@p_separator,
		    'pay_to',
			@p_separator,
			'payee_2',
			@p_separator,
		    'addr_line_1',
			@p_separator,
			'addr_line_2',
			@p_separator,
			'city',
			@p_separator,
			'state',
			@p_separator,
			'zip',
			@p_separator,
			'e_mail',
			@p_separator,
			'eor_employee_id',
			@p_separator,
			'box_1_amount',
			@p_separator,
			'royalties',
			@p_separator,
			'other_income',
			@p_separator,
			'fed_income_tax_withheld',
			@p_separator,
			'fishing_boat',
			@p_separator,
			'med_health',
			@p_separator,
			'non_employee_compensation',
			@p_separator,
			'sub_pmt_in_lieu_of_dividends',
			@p_separator,
			'sales',
			@p_separator,
			'crop_insurance',
			@p_separator,
			'golden_parachute',
			@p_separator,
			'pmt_attny',
			@p_separator,
			'sec409a_deferral',
			@p_separator,
			'sec409a_income',
			@p_separator,
			'state_1',
			@p_separator,
			'state_tax_1',
			@p_separator,
			state_income_1,
			@p_separator,
			state_2,
			@p_separator,
			state_tax_2,
			@p_separator,
			state_income_2,
			@p_separator,
			special,
			@p_separator,
			tin_notice
		   FROM #tmp_agg
		   JOIN capspay.eo_eor_employee 
			  ON [Eo_Eor_Employee].eor_employee_id = #tmp_agg.eor_employee_id
				AND [Eo_Eor_Employee].is_deleted = 0
			JOIN [CapsPay].[Eo_Eor_Employee_Master]
				ON [Eo_Eor_Employee_Master].[Eor_Employee_Master_Id] = [Eo_Eor_Employee].[Eor_Employee_Master_Id]
		   JOIN [CapsPay].[Eo_Eor_Employee_Address] 
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'P'
		   LEFT JOIN [CapsPay].[Eo_Eor_Employee_Address] mail_address
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'M'
			JOIN [CapsPay].[Aa_Eor] eor
				ON EOR.Eor_Id = #tmp_agg.eor_id
					AND eor.is_deleted = 0
					AND eor.Is_Active = 1
		   LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] 
				ON [Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] = [Eo_Eor_Loan_Out_Corp].[Eor_Loan_Out_Corp_Id]
			order by 1, 23

			SELECT
			CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN ISNULL([CapsPay].[Eo_Eor_Employee_Master].[SSN], SPACE(10)) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Fed_Id], SPACE(10)) END as Payee_Taxpayer_Id,
			CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN '2' ELSE '1' END AS tin_type,
			SPACE(1) AS corrected_ind,
		    CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN CONCAT(ISNULL([CapsPay].[Eo_Eor_Employee_Master].[First_Name], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Middle_Initial], ''), ' ' , ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Last_Name], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Corp_Name], '') END, '"') as pay_to,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN SPACE(30) ELSE CONCAT(ISNULL([CapsPay].[Eo_Eor_Employee_Master].[First_Name], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Middle_Initial], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[last_name], '')) END, '"') AS payee_2,
		    CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[Addr_Line_1], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_1], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_1], '') END, '"') as addr_line_1,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[Addr_Line_2],ISNULL([CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_2], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_2], '') END, '"') as addr_line_2,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[City], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[city], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[city], '') END, '"') as city,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[State], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[state], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[state], '') END, '"') as state,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[zip], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[zip], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[zip], '') END, '"') as zip,
			CONCAT('"', ISNULL([CapsPay].[Eo_Eor_Employee_Master].Email, SPACE(30)), '"') AS e_mail,
			[CapsPay].[Eo_Eor_Employee].eor_employee_id,
			#tmp_agg.box_1_amount,
			SPACE(1) AS royalties,
			SPACE(1) AS other_income,
			SPACE(1) AS fed_income_tax_withheld,
			SPACE(1) AS fishing_boat,
			space(1) as med_health,
			SPACE(1) AS non_employee_compensation,
			SPACE(1) AS sub_pmt_in_lieu_of_dividends,
			SPACE(1) AS sales,
			SPACE(1) AS crop_insurance,
			SPACE(1) AS golden_parachute,
			SPACE(1) AS pmt_attny,
			SPACE(1) AS sec409a_deferral,
			SPACE(1) AS sec409a_income,
			SPACE(1) AS state_1,
			SPACE(1) AS state_tax_1,
			SPACE(1) AS state_income_1,
			SPACE(1) AS state_2,
			SPACE(1) AS state_tax_2,
			SPACE(1) AS state_income_2,
			SPACE(1) AS special,
			SPACE(1) AS tin_notice
		   FROM #tmp_agg
		   JOIN capspay.eo_eor_employee 
			  ON [Eo_Eor_Employee].eor_employee_id = #tmp_agg.eor_employee_id
				AND [Eo_Eor_Employee].is_deleted = 0
			JOIN [CapsPay].[Eo_Eor_Employee_Master]
				ON [Eo_Eor_Employee_Master].[Eor_Employee_Master_Id] = [Eo_Eor_Employee].[Eor_Employee_Master_Id]
		   JOIN [CapsPay].[Eo_Eor_Employee_Address] 
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'P'
		   LEFT JOIN [CapsPay].[Eo_Eor_Employee_Address] mail_address
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'M'
			JOIN [CapsPay].[Aa_Eor] eor
				ON EOR.Eor_Id = #tmp_agg.eor_id
					AND eor.is_deleted = 0
					AND eor.Is_Active = 1
		   LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] 
				ON [Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] = [Eo_Eor_Loan_Out_Corp].[Eor_Loan_Out_Corp_Id]
			order by 1, 23
		END
		ELSE
		BEGIN
			SELECT
			CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN ISNULL([CapsPay].[Eo_Eor_Employee_Master].[SSN], SPACE(10)) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Fed_Id], SPACE(10)) END as Payee_Taxpayer_Id,
			CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN '2' ELSE '1' END AS tin_type,
			SPACE(1) AS corrected_ind,
		    CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN CONCAT(ISNULL([CapsPay].[Eo_Eor_Employee_Master].[First_Name], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Middle_Initial], ''), ' ' , ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Last_Name], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Corp_Name], '') END, '"') as pay_to,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN SPACE(30) ELSE CONCAT(ISNULL([CapsPay].[Eo_Eor_Employee_Master].[First_Name], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Middle_Initial], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[last_name], '')) END, '"') AS payee_2,
		    CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[Addr_Line_1], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_1], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_1], '') END, '"') as addr_line_1,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[Addr_Line_2],ISNULL([CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_2], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_2], '') END, '"') as addr_line_2,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[City], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[city], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[city], '') END, '"') as city,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[State], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[state], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[state], '') END, '"') as state,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[zip], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[zip], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[zip], '') END, '"') as zip,
			CONCAT('"', ISNULL([CapsPay].[Eo_Eor_Employee_Master].Email, SPACE(30)), '"') AS e_mail,
			[CapsPay].[Eo_Eor_Employee].eor_employee_id,
			#tmp_agg.box_1_amount,
			SPACE(1) AS royalties,
			SPACE(1) AS other_income,
			SPACE(1) AS fed_income_tax_withheld,
			SPACE(1) AS fishing_boat,
			space(1) as med_health,
			SPACE(1) AS non_employee_compensation,
			SPACE(1) AS sub_pmt_in_lieu_of_dividends,
			SPACE(1) AS sales,
			SPACE(1) AS crop_insurance,
			SPACE(1) AS golden_parachute,
			SPACE(1) AS pmt_attny,
			SPACE(1) AS sec409a_deferral,
			SPACE(1) AS sec409a_income,
			SPACE(1) AS state_1,
			SPACE(1) AS state_tax_1,
			SPACE(1) AS state_income_1,
			SPACE(1) AS state_2,
			SPACE(1) AS state_tax_2,
			SPACE(1) AS state_income_2,
			SPACE(1) AS special,
			SPACE(1) AS tin_notice
		   FROM #tmp_agg
		   JOIN capspay.eo_eor_employee 
			  ON [Eo_Eor_Employee].eor_employee_id = #tmp_agg.eor_employee_id
				AND [Eo_Eor_Employee].is_deleted = 0
			JOIN [CapsPay].[Eo_Eor_Employee_Master]
				ON [Eo_Eor_Employee_Master].[Eor_Employee_Master_Id] = [Eo_Eor_Employee].[Eor_Employee_Master_Id]
		   JOIN [CapsPay].[Eo_Eor_Employee_Address] 
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'P'
		   LEFT JOIN [CapsPay].[Eo_Eor_Employee_Address] mail_address
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'M'
			JOIN [CapsPay].[Aa_Eor] eor
				ON EOR.Eor_Id = #tmp_agg.eor_id
					AND eor.is_deleted = 0
					AND eor.Is_Active = 1
		   LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] 
				ON [Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] = [Eo_Eor_Loan_Out_Corp].[Eor_Loan_Out_Corp_Id]
			order by 1, 23

			SELECT
			CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN ISNULL([CapsPay].[Eo_Eor_Employee_Master].[SSN], SPACE(10)) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Fed_Id], SPACE(10)) END as Payee_Taxpayer_Id,
			CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN '2' ELSE '1' END AS tin_type,
			SPACE(1) AS corrected_ind,
		    CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN CONCAT(ISNULL([CapsPay].[Eo_Eor_Employee_Master].[First_Name], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Middle_Initial], ''), ' ' , ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Last_Name], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Corp_Name], '') END, '"') as pay_to,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN SPACE(30) ELSE CONCAT(ISNULL([CapsPay].[Eo_Eor_Employee_Master].[First_Name], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[Middle_Initial], ''), ' ', ISNULL([CapsPay].[Eo_Eor_Employee_Master].[last_name], '')) END, '"') AS payee_2,
		    CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[Addr_Line_1], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_1], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_1], '') END, '"') as addr_line_1,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[Addr_Line_2],ISNULL([CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_2], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_2], '') END, '"') as addr_line_2,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[City], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[city], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[city], '') END, '"') as city,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[State], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[state], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[state], '') END, '"') as state,
			CONCAT('"', CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN COALESCE(mail_address.[zip], ISNULL([CapsPay].[Eo_Eor_Employee_Address].[zip], '')) ELSE ISNULL([CapsPay].[Eo_Eor_Loan_Out_Corp].[zip], '') END, '"') as zip,
			CONCAT('"', ISNULL([CapsPay].[Eo_Eor_Employee_Master].Email, SPACE(30)), '"') AS e_mail,
			[CapsPay].[Eo_Eor_Employee].eor_employee_id,
			#tmp_agg.box_1_amount,
			SPACE(1) AS royalties,
			SPACE(1) AS other_income,
			SPACE(1) AS fed_income_tax_withheld,
			SPACE(1) AS fishing_boat,
			space(1) as med_health,
			SPACE(1) AS non_employee_compensation,
			SPACE(1) AS sub_pmt_in_lieu_of_dividends,
			SPACE(1) AS sales,
			SPACE(1) AS crop_insurance,
			SPACE(1) AS golden_parachute,
			SPACE(1) AS pmt_attny,
			SPACE(1) AS sec409a_deferral,
			SPACE(1) AS sec409a_income,
			SPACE(1) AS state_1,
			SPACE(1) AS state_tax_1,
			SPACE(1) AS state_income_1,
			SPACE(1) AS state_2,
			SPACE(1) AS state_tax_2,
			SPACE(1) AS state_income_2,
			SPACE(1) AS special,
			SPACE(1) AS tin_notice
		   FROM #tmp_agg
		   JOIN capspay.eo_eor_employee 
			  ON [Eo_Eor_Employee].eor_employee_id = #tmp_agg.eor_employee_id
				AND [Eo_Eor_Employee].is_deleted = 0
			JOIN [CapsPay].[Eo_Eor_Employee_Master]
				ON [Eo_Eor_Employee_Master].[Eor_Employee_Master_Id] = [Eo_Eor_Employee].[Eor_Employee_Master_Id]
		   JOIN [CapsPay].[Eo_Eor_Employee_Address] 
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'P'
		   LEFT JOIN [CapsPay].[Eo_Eor_Employee_Address] mail_address
				ON [Eo_Eor_Employee].[Eor_Employee_Id] = [Eo_Eor_Employee_Address].[Eor_Employee_Id]
				AND [Eo_Eor_Employee_Address].Is_Latest = 1
				AND [Eo_Eor_Employee_Address].Addr_Type = 'M'
			JOIN [CapsPay].[Aa_Eor] eor
				ON EOR.Eor_Id = #tmp_agg.eor_id
					AND eor.is_deleted = 0
					AND eor.Is_Active = 1
		   LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] 
				ON [Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] = [Eo_Eor_Loan_Out_Corp].[Eor_Loan_Out_Corp_Id]
			order by 1, 23
		END;
			
			
/*
select eor_id, count(*) 
from
(
select eor_id, eor_employee_id, sum(box_1) box_1, sum(box_7) box_7
FROM
(
SELECT -- pt.description, 
ee.eor_id,
ee.eor_employee_id, (tce.G_Gross) AS box_1, 0 AS box_7,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_1] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_1] END as addr_line_1,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_2] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_2] END as addr_line_2,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[city] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[city] END as city,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[state] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[state] END as state,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[zip] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[zip] END as zip,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[country] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[country] END as country
FROM CapsPay.Tc_Timecard_Gross tce (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch  (NOLOCK) ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
	AND tce.is_deleted = 0
	AND tch.is_deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet sheet  (NOLOCK) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
	AND sheet.is_deleted = 0
INNER JOIN CapsPay.Pr_Pay_Type pt  (NOLOCK) ON pt.Pay_Type_Id = tce.Pay_Type_Id
	AND pt.is_deleted = 0
INNER JOIN CapsPay.Pr_Invoice_Group ig  (NOLOCK) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id 
	AND ig.is_deleted = 0
INNER JOIN Capspay.eo_eor_employee ee (NOLOCK) ON sheet.eor_employee_id = ee.eor_employee_id
	and ee.is_deleted = 0
INNER JOIN Capspay.aa_employee_type et (NOLOCK) ON sheet.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
WHERE tce.Is_Deleted = 0 AND tch.Is_Deleted = 0 AND sheet.Is_Deleted = 0 AND pt.Is_Deleted = 0 AND ig.Is_Deleted = 0 
AND ig.Is_Sent_To_Accounting = 1
-- AND ig.Eor_Id = 1
and ig.pay_date between '2016-01-01' and '2016-12-31'
 and pt.pay_type = '71'
-- group by ee.eor_id, ee.eor_employee_id
-- , pt.description
union all
SELECT -- pt.description, 
ee.eor_id,
ee.eor_employee_id, (tce.[Other_Pay_Total_Gross]) AS box_1, 0 as box_7,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_1] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_1] END as addr_line_1,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_2] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_2] END as addr_line_2,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[city] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[city] END as city,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[state] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[state] END as state,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[zip] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[zip] END as zip,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[country] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[country] END as country
FROM CapsPay.Tc_Other_Pay tce (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch  (NOLOCK) ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
	AND tce.is_deleted = 0
	AND tch.is_deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet sheet  (NOLOCK) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
	AND sheet.is_deleted = 0
INNER JOIN CapsPay.Pr_Pay_Type pt  (NOLOCK) ON pt.Pay_Type_Id = tce.Pay_Type_Id
	AND pt.is_deleted = 0
INNER JOIN CapsPay.Pr_Invoice_Group ig  (NOLOCK) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id 
	AND ig.is_deleted = 0
INNER JOIN Capspay.eo_eor_employee ee (NOLOCK) ON sheet.eor_employee_id = ee.eor_employee_id
	and ee.is_deleted = 0
INNER JOIN Capspay.aa_employee_type et (NOLOCK) ON sheet.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] corp on corp.eor_loan_out_corp_id = ee.eor_loan_out_corp_id
	and corp.is_deleted = 0
LEFT JOIN [CapsPay].[Eo_Eor_Employee_Address] addr on ee.eor_employee_id = addre.eor_employee_id
	and addr.is_deleted = 0
	and addr.is_latest = 1
WHERE tce.Is_Deleted = 0 AND tch.Is_Deleted = 0 AND sheet.Is_Deleted = 0 AND pt.Is_Deleted = 0 AND ig.Is_Deleted = 0 
AND ig.Is_Sent_To_Accounting = 1
-- AND ig.Eor_Id = 1
and ig.pay_date between '2016-01-01' and '2016-12-31'
and pt.pay_type = '71'
-- group by ee.eor_id, ee.eor_employee_id -- , pt.description
union all
SELECT -- pt.description, 
ee.eor_id,
ee.eor_employee_id, tce.[Expense_Amount] AS box_1, 0 as box_7,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_1] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_1] END as addr_line_1,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[Addr_Line_2] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[Addr_Line_2] END as addr_line_2,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[city] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[city] END as city,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[state] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[state] END as state,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[zip] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[zip] END as zip,
CASE WHEN [CapsPay].[Eo_Eor_Employee].[Eor_Loan_Out_Corp_Id] IS NULL THEN [CapsPay].[Eo_Eor_Employee_Address].[country] ELSE [CapsPay].[Eo_Eor_Loan_Out_Corp].[country] END as country
FROM CapsPay.Tc_Expense tce (NOLOCK)
INNER JOIN CapsPay.Tc_Timecard_Header tch  (NOLOCK) ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
	AND tce.is_deleted = 0
	AND tch.is_deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet sheet  (NOLOCK) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
	AND sheet.is_deleted = 0
INNER JOIN CapsPay.Pr_Pay_Type pt  (NOLOCK) ON pt.Pay_Type_Id = tce.Pay_Type_Id
	AND pt.is_deleted = 0
INNER JOIN CapsPay.Pr_Invoice_Group ig  (NOLOCK) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id 
	AND ig.is_deleted = 0
INNER JOIN Capspay.eo_eor_employee ee (NOLOCK) ON sheet.eor_employee_id = ee.eor_employee_id
	and ee.is_deleted = 0
INNER JOIN Capspay.aa_employee_type et (NOLOCK) ON sheet.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] corp on corp.eor_loan_out_corp_id = ee.eor_loan_out_corp_id
	and corp.is_deleted = 0
LEFT JOIN [CapsPay].[Eo_Eor_Employee_Address] addr on ee.eor_employee_id = addre.eor_employee_id
	and addr.is_deleted = 0
	and addr.is_latest = 1
WHERE tce.Is_Deleted = 0 AND tch.Is_Deleted = 0 AND sheet.Is_Deleted = 0 AND pt.Is_Deleted = 0 AND ig.Is_Deleted = 0 
AND ig.Is_Sent_To_Accounting = 1
-- AND ig.Eor_Id = 1
and ig.pay_date between '2016-01-01' and '2016-12-31'
and pt.pay_type = '71'
-- GROUP BY ee.eor_id, ee.eor_employee_id
) agg
group by eor_employee_id, eor_id
having sum(box_1) > 600
) eor
group by Eor_Id
select ba.batch_id, inv.Invoice_Num
from capspay.pa_batch ba
join capspay.pr_invoice inv on ba.Invoice_Id = inv.invoice_id
and ba.is_deleted = 0
and inv.is_deleted = 0
and ba.batch_id = 438957
*/

END
