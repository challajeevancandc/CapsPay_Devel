--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where SSN = '332-27-9175' --'134-37-7735' --'174-61-1592' --'127-58-0828'
--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where for_corps = 'I'
--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where for_corps = 'C'
--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where Eor_Employee_Id = 602439
--SELECT SSN, count(distinct for_corps) FROM [CapsPay].[vw_data_migration_direct_deposit] 
--group by SSN
--having count(distinct for_corps) > 1
--testing employee with multiple DDs and Sequences > 1
--SELECT * FROM CapsPay.vw_data_migration_direct_deposit where Sequence > 1 order by SSN
--select * from CapsPay.Eo_Eor_Employee_Payment where Eor_Employee_Payment_ID in (299344)
--select * from CapsPay.Eo_Eor_Employee where Eor_Employee_Id = 1948432
--update CapsPay.Eo_Eor_Employee_Payment set Sequence = 4 where Eor_Employee_Payment_Id = 240765  --156628
--update CapsPay.Eo_Eor_Employee_Payment set Sequence = 6 where Eor_Employee_Payment_Id = 240763 --156629
--update CapsPay.Eo_Eor_Employee_Payment set Sequence = 9 where Eor_Employee_Payment_Id = 240764 --156630
--check if any DDs are missing employee info
--select A.* from [CapsPay].[vw_data_migration_direct_deposit] A
--left join [CapsPay].[vw_data_migration_employees] B on B.ssn = A.ssn
--where B.ssn is null
--select * from [CapsPay].[vw_data_migration_direct_deposit]
--where ssn not in (select distinct SSN from  [CapsPay].[vw_data_migration_employees])

CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_direct_deposit]
AS

WITH CTE AS (
	SELECT 
		ssn,
		Eor_Employee_Payment_Id,
		aba_number,
		dfi_account_num,
		activation_date,
		expiration_date,
		production_comp,
		project_number,
		direct_deposit,
		dd_delivery_meth,
		pay_code,
		account_type,
		flat_amount,
		rate,
		payroll_company,
		deal_memo_number,
		for_corps,
		tax_id_number,
		producer_number,
		dd_account_num,
		dd_bank_code,
		account_name,
		building_soc_ref,
		special_options,
		entry_login_name,
		date_entered,
		time_entered,
		in_use,
		external_source,
		bank_name,
		created_by,
		created_ts,
		updated_by,
		updated_ts,
		--Sequence,
		ROW_NUMBER() OVER (PARTITION BY SSN ORDER BY for_corps desc, Sequence) AS processing_order
	FROM (
		--DD from Individuals (W2)
		SELECT DISTINCT 
			D.SSN,
			B.Eor_Employee_Payment_Id,
			B.Eor_Employee_Id,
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
			'I' as for_corps,		--CASE WHEN C.Eor_Loan_Out_Corp_Id IS NULL THEN 'I' ELSE 'C' END as for_corps,
			NULL as tax_id_number,	--CASE WHEN C.Eor_Loan_Out_Corp_Id IS NULL THEN NULL ELSE CONCAT(LEFT(E.Fed_Id, 2), '-', RIGHT(E.Fed_Id, 7)) END as tax_id_number,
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
			B.Sequence,
			'CAPS' as created_by,
			GETDATE() as created_ts,
			NULL as updated_by,
			NULL as updated_ts
			--ROW_NUMBER() OVER (PARTITION BY A.SSN ORDER BY B.Sequence) AS processing_order
		FROM CapsPay.Eo_Eor_Employee_Payment B WITH (NOLOCK)
		INNER JOIN CapsPay.Eo_Eor_Employee C WITH (NOLOCK) ON C.Eor_Employee_Id = B.Eor_Employee_Id AND C.Is_Deleted = 0 AND C.Status = 'A' AND C.Employee_Type_Id <> 2  -- Not Loan-Out
		--INNER JOIN CapsPay.Eo_Eor_Employee_Master A WITH (NOLOCK) ON A.Eor_Employee_Master_ID = C.Eor_Employee_Master_ID AND A.Is_Deleted = 0
		INNER JOIN CapsPay.vw_data_migration_employees D WITH (NOLOCK) ON D.Eor_Employee_Master_ID = C.Eor_Employee_Master_ID --REPLACE(D.SSN, '-', '') = A.SSN_SIN
		WHERE 1=1
		AND B.Is_Deleted = 0
		AND C.Is_Direct_Deposit = 1  --enabled DD

		UNION ALL

		--DD from Loan-outs
		SELECT DISTINCT 
			CONCAT(LEFT(A.SSN,3),'-',SUBSTRING(A.SSN,4,2),'-',RIGHT(A.SSN,4)) as SSN,
			B.Eor_Employee_Payment_Id,
			B.Eor_Employee_Id,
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
			'C' as for_corps,
			E.tax_id_number,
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
			B.Sequence,
			'CAPS' as created_by,
			GETDATE() as created_ts,
			NULL as updated_by,
			NULL as updated_ts
			--ROW_NUMBER() OVER (PARTITION BY A.SSN ORDER BY B.Sequence) AS processing_order
		FROM CapsPay.Eo_Eor_Employee_Payment B WITH (NOLOCK)
		INNER JOIN CapsPay.Eo_Eor_Employee C WITH (NOLOCK) ON C.Eor_Employee_Id = B.Eor_Employee_Id AND C.Is_Deleted = 0 AND C.Status = 'A' AND C.Employee_Type_Id = 2  -- Loan-Out
		INNER JOIN CapsPay.vw_data_migration_loan_outs E WITH (NOLOCK) ON E.Eor_Loan_Out_Corp_Id = C.Eor_Loan_Out_Corp_Id 
		INNER JOIN CapsPay.Eo_Eor_Employee_Master A WITH (NOLOCK) ON A.Eor_Employee_Master_ID = C.Eor_Employee_Master_ID AND A.Is_Deleted = 0
		WHERE 1=1
		AND B.Is_Deleted = 0
		AND C.Is_Direct_Deposit = 1  --enabled DD
	) X
)

SELECT 
ssn,
Eor_Employee_Payment_Id,
aba_number,
dfi_account_num,
activation_date,
expiration_date,
production_comp,
project_number,
direct_deposit,
dd_delivery_meth,
pay_code,
account_type,
flat_amount,
rate,
payroll_company,
deal_memo_number,
for_corps,
tax_id_number,
producer_number,
dd_account_num,
dd_bank_code,
account_name,
building_soc_ref,
special_options,
entry_login_name,
date_entered,
time_entered,
in_use,
external_source,
bank_name,
--Sequence,
processing_order,
created_by,
created_ts,
updated_by,
updated_ts
FROM CTE


GO

