--SELECT * FROM CapsPay.vw_data_migration_employee_state_w4 where SSN = '111111111'  --'172-23-3058' --in ('139-28-3081', '154-12-8191')
--SELECT * FROM CapsPay.vw_data_migration_employee_state_w4 where exemptions > 999 or added_exempts > 999
--SELECT * FROM CapsPay.vw_data_migration_employee_state_w4 where isnull(state, '') = '' -- added_amount = '' order by SSN --
--select distinct added_amount from CapsPay.vw_data_migration_employee_state_w4
--check for SSNs with multiple state W4s
--SELECT SSN, count(distinct [State]) FROM [CapsPay].[vw_data_migration_employee_state_w4] 
--group by SSN
--having count(distinct [State]) > 1
--check for duplicates per SSN and state
--SELECT SSN, [State], count(*) FROM [CapsPay].[vw_data_migration_employee_state_w4] 
--group by SSN, [State]
--having count(*) > 1
--select Eor_Employee_Id, count(distinct State) from CapsPay.Eo_Eor_Employee_W4_State where Is_Deleted = 0 group by Eor_Employee_Id having Count(distinct State) > 1 order by Eor_Employee_Id 
--select * from CapsPay.Eo_Eor_Employee_W4_State where Is_Deleted = 0 and Eor_Employee_Id= 563299 order by Eor_Employee_Id, state
--select * from CapsPay.Eo_Eor_Employee where Eor_Employee_Id = 563299
--select * from CapsPay.Eo_Eor_Employee_Master where Eor_Employee_Master_Id = 1683390
--select top 100 * from CapsPay.Eo_Eor_Employee_W4_State where Is_Deleted = 0 and Is_Current_State_W4 = 1
--select distinct Internal_Param_Name from CapsPay.Eo_Eor_Employee_W4_State where Is_Deleted = 0 
--select top 100 * from CapsPay.Eo_Eor_Employee_W4_State where Is_Deleted = 0 and Internal_Param_Name = 'SPOUSEWORKS'
--SELECT distinct [state], [Value] FROM Capspay.Eo_Eor_Employee_W4_State where Internal_Param_Name = 'FILINGSTATUS' and Is_Deleted = 0
--SELECT top 100 * FROM Capspay.Eo_Eor_Employee_W4_State where Internal_Param_Name = 'FILINGSTATUS' and Is_Deleted = 0 and Value = '0' and State not in ('AL', 'LA') order by Updated_On desc
--SELECT * FROM CapsPay.vw_data_migration_employee_state_w4 where isnull(marital_status, '') = ''
--select C.SSN, b.Eor_Employee_Id, a.* 
--from CapsPay.Eo_Eor_Employee_W4_State A 
--inner join CapsPay.Eo_Eor_Employee B on B.Eor_Employee_Id = A.Eor_Employee_Id and B.Is_Deleted = 0
--inner join CapsPay.Eo_Eor_Employee_Master C on C.Eor_Employee_Master_Id = B.Eor_Employee_Master_Id and C.Is_Deleted = 0
--where A.Is_Deleted = 0 
----and Eor_Employee_Id= 563299 
--and C.ssn in ('173133971') --'620072674', '622287504')
--order by C.SSN, b.Eor_Employee_Id, a.state

CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_employee_state_w4]
AS

WITH CTE AS (
	SELECT DISTINCT 
		B1.ssn,
		B1.[State],
		NULL as payroll_company,
		NULL as production_comp,
		'Y' as form_on_file,
		CASE 
			WHEN B1.[State] in ('AL', 'VT') AND B1.FILINGSTATUS = 'MS' THEN 'F'
			--WHEN B1.[State] IN ('NJ', 'VT') AND B1.FILINGSTATUS = 'MS' THEN 'M'
			--WHEN B1.[State] IN ('DC') AND B1.FILINGSTATUS IN ('MS', 'MJ', 'MDS') THEN 'M'
			WHEN B1.[State] = 'GA' AND B1.FILINGSTATUS IN ('A', 'E') THEN 'S' 
			WHEN B1.[State] = 'GA' AND B1.FILINGSTATUS = 'B' THEN 'F'
			WHEN B1.[State] = 'GA' AND B1.FILINGSTATUS = 'C' THEN 'J'
			WHEN B1.[State] = 'GA' AND B1.FILINGSTATUS = 'D' THEN 'H'
			--WHEN B1.[State] = 'VT' AND B1.FILINGSTATUS = 'MH' THEN 'S' 
			WHEN B1.FILINGSTATUS IN ('MH', 'MS', 'MJ', 'MDS', 'M1', 'M2') THEN 'M' 
			WHEN (ISNULL(B1.FILINGSTATUS, '') = '') OR (B1.FILINGSTATUS = '0' AND B1.[STATE] NOT IN ('LA', 'AL')) THEN 'S'
			ELSE ISNULL(B1.FILINGSTATUS, 'S')  -- default to S if NULL
		END as marital_status,
		--B1.FILINGSTATUS as FILINGSTATUS,
		NULL as filing_status,
		B1.SPOUSEWORKS as spouse_works,
		IIF(ISNULL(B1.TOTALALLOWANCES, 0) > 999, 0, ISNULL(B1.TOTALALLOWANCES, 0)) as exemptions,
		CASE WHEN B1.WITHHOLDINGCODE = 'NO_FORM' THEN 'Z' ELSE B1.WITHHOLDINGCODE END as ct_withhold_code,
		B1.EXEMPT as is_exempt,
		--ISNULL(B1.ADDITIONALWITHHOLDING, 0) as added_amount,  
		CASE WHEN ISNUMERIC(B1.ADDITIONALWITHHOLDING) = 0 THEN '0' ELSE ISNULL(B1.ADDITIONALWITHHOLDING, '0') END as added_amount,  
		NULL as added_percent,
		NULL as remarks,  
		GETDATE() as effective_date, --B1.effective_date,
		NULL as expiration_date,
		'CAPS' as external_source,
		NULL as special_options,
		NULL as entry_login_name,
		CONVERT(DATE, GETDATE()) as date_entered, --FORMAT(CAST(B.CreatedDate AS DATE), 'yyyy-MM-dd') as date_entered,  
		CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered, --CONVERT(VARCHAR(8), B.CreatedDate, 108) as time_entered,
		NULL as in_use,
		B1.NONRESCERTIFICATE as is_non_resident,
		B1.PERSONALBLINDNESS as is_blind,
		B1.SPOUSEBLINDNESS as is_spouse_blind,
		IIF(ISNULL(B1.ADDITIONALALLOWANCES, 0) > 999, 0, ISNULL(B1.ADDITIONALALLOWANCES, 0)) as added_exempts,
		NULL as override_amount,
		ISNULL(B1.PERCENTSTATE, 0) as override_percent,
		ISNULL(B1.REDUCED_WH_AMT, 0) as reduced_amount,
		NULL as lower_rate,
		NULL as table_rate_ref,
		NULL as is_resident_nyc,
		ISNULL(B1.ADDITIONALWHNYC, 0) as added_amt_nyc,
		NULL as is_resident_yo,
		ISNULL(B1.ADDITIONALWHYONKERS, 0) as added_amt_yo,
		'CAPS' as created_by,
		GETDATE() as created_ts,
		NULL as updated_by,
		NULL as updated_ts,
		ROW_NUMBER() OVER (PARTITION BY B1.SSN, B1.[state] ORDER BY B1.[state], B1.effective_date desc) as Seq
	FROM (SELECT
				B.ssn,
				C.[State],
				C.effective_date,
				MAX(CASE WHEN C.Internal_Param_Name = 'FILINGSTATUS' THEN C.Value END) as 'FILINGSTATUS',
				MAX(CASE WHEN C.Internal_Param_Name = 'EXEMPT' THEN (CASE WHEN ISNULL(C.Value, 'FALSE') = 'FALSE' THEN 'N' ELSE 'Y' END) END) as 'EXEMPT',
				MAX(CASE WHEN (C.State <> 'GA' AND C.Internal_Param_Name = 'ADDITIONALALLOWANCES') OR C.Internal_Param_Name IN ('PERSONALEXEMPTION', 'PERSONALEXEMPTIONS', 'DEPENDENTEXEMPTIONS', 'TOTALALLOWANCESNYC') THEN C.Value END) as 'ADDITIONALALLOWANCES',
				MAX(CASE WHEN ((C.State = 'GA' AND C.Internal_Param_Name = 'ADDITIONALALLOWANCES') OR C.Internal_Param_Name IN ('TOTALALLOWANCES', 'TOTAL_ALLOWANCES')) THEN C.Value END) as 'TOTALALLOWANCES',
				MAX(CASE WHEN C.Internal_Param_Name = 'ADDITIONALWITHHOLDING' THEN C.Value END) as 'ADDITIONALWITHHOLDING',
				MAX(CASE WHEN C.Internal_Param_Name = 'REDUCED_WH_AMT' THEN C.Value END) as 'REDUCED_WH_AMT',
				MAX(CASE WHEN C.Internal_Param_Name = 'NONRESCERTIFICATE' THEN (CASE WHEN ISNULL(C.Value, 'FALSE') = 'FALSE' THEN 'N' ELSE 'Y' END) END) as 'NONRESCERTIFICATE',
				MAX(CASE WHEN C.Internal_Param_Name = 'WITHHOLDINGCODE' THEN C.Value END) as 'WITHHOLDINGCODE',
				MAX(CASE WHEN C.Internal_Param_Name = 'PERCENTSTATE' THEN C.Value END) as 'PERCENTSTATE',
				MAX(CASE WHEN C.Internal_Param_Name = 'PERSONALBLINDNESS' THEN (CASE WHEN ISNULL(C.Value, 'FALSE') = 'FALSE' THEN 'N' ELSE 'Y' END) END) as 'PERSONALBLINDNESS',
				MAX(CASE WHEN C.Internal_Param_Name = 'SPOUSEBLINDNESS' THEN (CASE WHEN ISNULL(C.Value, 'FALSE') = 'FALSE' THEN 'N' ELSE 'Y' END) END) as 'SPOUSEBLINDNESS',
				MAX(CASE WHEN C.Internal_Param_Name = 'SPOUSEWORKS' THEN (CASE WHEN ISNULL(C.Value, 'FALSE') = 'FALSE' THEN 'N' ELSE 'Y' END) END) as 'SPOUSEWORKS',
				MAX(CASE WHEN C.Internal_Param_Name = 'ADDITIONALWH-NYC' THEN C.Value END) as 'ADDITIONALWHNYC',
				MAX(CASE WHEN C.Internal_Param_Name = 'ADDITIONALWH-YONKERS' THEN C.Value END) as 'ADDITIONALWHYONKERS'
			FROM CapsPay.Eo_Eor_Employee_W4_State C WITH (NOLOCK)  
			INNER JOIN CapsPay.Eo_Eor_Employee A WITH (NOLOCK) ON A.Eor_Employee_Id = C.Eor_Employee_Id AND A.Is_Deleted = 0 AND A.Status = 'A' AND A.Eor_Id in (1,3) AND A.Employee_Type_Id <> 2  -- not loan-out
			INNER JOIN CapsPay.vw_data_migration_employees B WITH (NOLOCK) ON B.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID
			WHERE 1=1
				AND C.Is_Deleted = 0
				--AND C.Is_Current_State_W4 = 1 
				--AND B.ssn = '111111111' AND C.State = 'VT'
				AND ISNULL(C.[State], '') <> ''
			GROUP BY
				B.ssn,
				C.[State],
				C.effective_date
			--ORDER BY B.ssn
		) B1
)

SELECT SSN, [state], payroll_company, production_comp, form_on_file, marital_status, filing_status, spouse_works, exemptions, ct_withhold_code, is_exempt, added_amount, added_percent, remarks, effective_date, expiration_date, 
	external_source, special_options, entry_login_name, date_entered, time_entered, in_use, is_non_resident, is_blind, is_spouse_blind, added_exempts, override_amount, override_percent, reduced_amount, 
	lower_rate, table_rate_ref, is_resident_nyc, added_amt_nyc, is_resident_yo, added_amt_yo, created_by, created_ts, updated_by, updated_ts, seq
FROM CTE WITH (NOLOCK)
WHERE Seq = 1
--AND ssn = '130-06-6308'

GO

