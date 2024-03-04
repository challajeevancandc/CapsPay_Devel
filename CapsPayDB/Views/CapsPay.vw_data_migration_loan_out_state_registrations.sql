--SELECT * FROM CapsPay.vw_data_migration_loan_out_state_registrations where SSN = '498-84-6137'
--SELECT * FROM CapsPay.vw_data_migration_loan_out_state_registrations where TAX_ID_NUMBER in ('00-0185785', '00-0648061', '00-0356721')
--SELECT * FROM CapsPay.vw_data_migration_loan_out_state_registrations where Eor_Employee_Id = 602439
--select * from CapsPay.Eo_Eor_Employee

CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_loan_out_state_registrations]
AS

SELECT DISTINCT 
		A.Eor_Loan_Out_Corp_Id,
		B.TAX_ID_NUMBER as TAX_ID_NUMBER,
		A.State as [STATE],
		A.State_Registration_Id as STATE_ID_NUMBER,
		NULL as VALIDATE_DATE,   --A.Updated_On
		'V' as VALIDATE_STATUS,
		NULL as SPECIAL_OPTIONS,
		NULL as ENTRY_LOGIN_NAME,
		CONVERT(DATE, GETDATE()) as DATE_ENTERED,
		CONVERT(VARCHAR(8), GETDATE(), 108) as TIME_ENTERED,
		NULL as IN_USE,
		'CAPS' as EXTERNAL_SOURCE,
		'CAPS' as CREATED_BY,
		GETDATE() as CREATED_TS,
		NULL as UPDATED_BY,
		NULL as UPDATED_TS
FROM CapsPay.Eo_Eor_Loan_Out_Corp_State A WITH (NOLOCK)
INNER JOIN Capspay.vw_data_migration_loan_outs B ON B.Eor_Loan_Out_Corp_Id = A.Eor_Loan_Out_Corp_Id
WHERE 1=1
	AND A.Is_Deleted = 0
	AND A.Status = 'ACT'  --Active


GO

