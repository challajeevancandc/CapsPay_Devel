--SELECT * FROM CapsPay.vw_data_migration_employee_federal_w4 where SSN in ('226-93-0624')
--SELECT * FROM CapsPay.vw_data_migration_employee_federal_w4 where SSN like '-%'
--select * from CapsPay.Eo_Eor_Employee_W4_Fed where Is_Current_W4_Federal = 1
--SELECT SSN, count(*) FROM [CapsPay].[vw_data_migration_employee_federal_w4] 
--group by SSN
--having count(*) > 1
--check if any employees are missing W4 info
--select A.* 
--from [CapsPay].[vw_data_migration_employees] A
--left join [CapsPay].[vw_data_migration_employee_federal_w4] B on B.ssn = A.ssn
--where B.ssn is null
--and A.TAX_ID_NUMBER is null -- not loan outs

CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_employee_federal_w4]
AS

WITH CTE AS (
	SELECT DISTINCT 
		B.ssn,
		NULL as payroll_company,
		NULL as production_comp,
		'Y' as form_on_file,
		CASE 
			WHEN C.Filing_Status = 1 THEN 'S'
			WHEN C.Filing_Status = 2 THEN 'J'  --Married
			WHEN C.Filing_Status = 3 THEN 'H'
			ELSE NULL
		END as filing_status,
		CASE WHEN C.Is_Multiple_Jobs = 1 THEN 'Y' ELSE 'N' END as multiple_jobs,
		C.Dependent_Amounts as claim_amount,
		C.Other_Income as other_income,
		C.Deductions as other_deductions,
		C.Additional_Wh as other_with_holding,
		CASE WHEN C.Is_Fwt_Exempt = 1 THEN 'Y' ELSE 'N' END as is_exempt,
		CASE WHEN A.Employee_Type_Id NOT IN (1,2) THEN 'Y' ELSE 'N' END as is_non_resident,  --NRA
		C.effective_date,
		NULL as expiration_date,
		'CAPS' as external_source,
		NULL as special_options,
		NULL as entry_login_name,
		CONVERT(DATE, GETDATE()) as date_entered, --FORMAT(CAST(B.CreatedDate AS DATE), 'yyyy-MM-dd') as date_entered,  
		CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered, --CONVERT(VARCHAR(8), B.CreatedDate, 108) as time_entered,
		NULL as in_use,
		'CAPS' as created_by,
		GETDATE() as created_ts,
		NULL as updated_by,
		NULL as updated_ts,
		ROW_NUMBER() OVER (PARTITION BY B.SSN ORDER BY C.Effective_Date desc) AS Seq
	FROM CapsPay.Eo_Eor_Employee_W4_Fed C WITH (NOLOCK)  
	INNER JOIN CapsPay.Eo_Eor_Employee A WITH (NOLOCK) ON A.Eor_Employee_Id = C.Eor_Employee_Id AND A.Is_Deleted = 0 AND A.Status = 'A' AND A.Eor_Id in (1,3) AND A.Employee_Type_Id <> 2  -- not loan-out
	INNER JOIN CapsPay.vw_data_migration_employees B WITH (NOLOCK) ON B.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID
	WHERE 1=1
	AND C.Is_Deleted = 0
	AND C.Is_Latest = 1 
	--AND C.Is_Current_W4_Federal = 1  -- this is not reliable
)

SELECT SSN, payroll_company, production_comp, form_on_file, filing_status, multiple_jobs, claim_amount, other_income, other_deductions, other_with_holding, is_exempt, is_non_resident, Effective_Date, expiration_date, 
	SPECIAL_OPTIONS, ENTRY_LOGIN_NAME, DATE_ENTERED, TIME_ENTERED, IN_USE, EXTERNAL_SOURCE, CREATED_BY, CREATED_TS, UPDATED_BY, UPDATED_TS
FROM CTE WITH (NOLOCK)
WHERE Seq = 1

GO

