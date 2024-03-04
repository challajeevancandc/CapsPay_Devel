--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where SSN = '498-84-6137'
--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where SSN like '-%'
--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where Eor_Employee_Id = 602439


CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_direct_deposit]
AS

SELECT DISTINCT 
	D.SSN,
	B.Eor_Employee_Payment_Id,
	B.Eor_Employee_Id,
	--B.Employee_Payment_ID,
	B.Bank_Route as aba_number,
	B.Bank_Acct as dfi_account_num,
	NULL as activation_date,
	NULL as expiration_date,
	NULL as production_comp,
	NULL as project_number,
	'Y' as direct_deposit,
	'E' as dd_delivery_meth,
	NULL as pay_code,
	B.Acct_Type as account_type,
	CASE WHEN B.Split_By = 'F' THEN Percent_Amount ELSE 0 END as flat_amount,
	CASE WHEN B.Split_By = 'P' THEN Percent_Amount ELSE 0 END as rate,   --percentage
	NULL as payroll_company,
	NULL as deal_memo_number,
	CASE WHEN C.Eor_Loan_Out_Corp_Id IS NULL THEN 'I' ELSE 'C' END as for_corps,
	NULL as tax_id_number,
	NULL as producer_number,
	NULL as dd_account_num,
	NULL as dd_bank_code,
	NULL as account_name,
	NULL as building_soc_ref,
	NULL as special_options,
	NULL as entry_login_name,
	CONVERT(DATE, GETDATE()) as date_entered, --FORMAT(CAST(B.CreatedDate AS DATE), 'yyyy-MM-dd') as date_entered,  
	CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered, --CONVERT(VARCHAR(8), B.CreatedDate, 108) as time_entered,
	NULL as in_use,
	'CAPS' as external_source,
	B.Bank_Name as bank_name,
	B.Sequence as processing_order,
	'CAPS' as created_by,
	GETDATE() as created_ts,
	NULL as updated_by,
	NULL as updated_ts
FROM CapsPay.Eo_Eor_Employee_Payment B WITH (NOLOCK)
INNER JOIN CapsPay.Eo_Eor_Employee C WITH (NOLOCK) ON C.Eor_Employee_Id = B.Eor_Employee_Id AND C.Is_Deleted = 0
INNER JOIN CapsPay.Eo_Eor_Employee_Master A WITH (NOLOCK) ON A.Eor_Employee_Master_ID = C.Eor_Employee_Master_ID AND A.Is_Deleted = 0
INNER JOIN CapsPay.vw_data_migration_employees D WITH (NOLOCK) ON D.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID --REPLACE(D.SSN, '-', '') = A.SSN_SIN
WHERE 1=1
AND C.Is_Direct_Deposit = 1
AND B.Is_Deleted = 0


GO

