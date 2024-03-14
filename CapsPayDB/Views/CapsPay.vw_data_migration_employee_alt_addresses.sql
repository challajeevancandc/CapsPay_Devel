--SELECT * FROM CapsPay.vw_data_migration_employee_alt_addresses where SSN  = '154-84-4327' --in ('139-28-3081', '154-12-8191')
--SELECT * FROM CapsPay.vw_data_migration_employee_alt_addresses where SSN like '-%'
--SELECT SSN, count(*) FROM [CapsPay].[vw_data_migration_employee_alt_addresses] 
--group by SSN
--having count(*) > 1
--select B.SSN, A.Eor_employee_id, A.Eor_Employee_Master_Id, A.Employee_Type_Id, A.Status, C.*
--FROM CapsPay.Eo_Eor_Employee_Address C WITH (NOLOCK)  
--INNER JOIN CapsPay.Eo_Eor_Employee A WITH (NOLOCK) ON A.Eor_Employee_Id = C.Eor_Employee_Id AND A.Is_Deleted = 0 AND A.Status = 'A' AND A.Employee_Type_Id <> 2  -- not loan-out
--INNER JOIN CapsPay.vw_data_migration_employees B WITH (NOLOCK) ON B.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID --REPLACE(B.SSN, '-', '') = A.SSN_SIN
--INNER JOIN CapsPay.Eo_Eor_Employee_Master B WITH (NOLOCK) ON B.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID 
--WHERE 1=1
--AND C.Is_Deleted = 0
--AND C.Addr_Type = 'M'
--AND C.Is_Latest = 1 
--and B.SSN = '154-84-4327'
--and A.Eor_Employee_Master_Id = 1698519


CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_employee_alt_addresses]
AS

WITH CTE AS (
	SELECT DISTINCT 
		B.SSN,
		1 as address_number,
		null as address_date,
		NULL as [name],
		C.Addr_Line_1 as address_line_1,
		C.Addr_Line_2 as address_line_2,
		NULL as address_line_3,
		NULL as address_line_4,
		C.City as city,
		NULL as county_code,
		C.State as [state],
		C.Zip as zip_code,
		C.Country as country_code,
		NULL as reason,
		null as address_style_id,
		NULL as special_options,
		NULL as entry_login_name,
		CONVERT(DATE, GETDATE()) as date_entered, --FORMAT(CAST(B.CreatedDate AS DATE), 'yyyy-MM-dd') as date_entered,  
		CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered, --CONVERT(VARCHAR(8), B.CreatedDate, 108) as time_entered,
		NULL as in_use,
		'CAPS' as external_source,
		'CAPS' as created_by,
		GETDATE() as created_ts,
		NULL as updated_by,
		NULL as updated_ts,
		ROW_NUMBER() OVER (PARTITION BY B.SSN ORDER BY C.Effective_Date desc) AS Seq
	FROM CapsPay.Eo_Eor_Employee_Address C WITH (NOLOCK)  
	INNER JOIN CapsPay.Eo_Eor_Employee A WITH (NOLOCK) ON A.Eor_Employee_Id = C.Eor_Employee_Id AND A.Is_Deleted = 0 AND A.Status = 'A' AND A.Employee_Type_Id <> 2  -- not loan-out
	INNER JOIN CapsPay.vw_data_migration_employees B WITH (NOLOCK) ON B.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID --REPLACE(B.SSN, '-', '') = A.SSN_SIN
	WHERE 1=1
	AND C.Is_Deleted = 0
	AND C.Addr_Type = 'M' 
	AND C.Is_Latest = 1 
)

SELECT SSN, ADDRESS_NUMBER, ADDRESS_DATE, ADDRESS_LINE_1, ADDRESS_LINE_2, ADDRESS_LINE_3, ADDRESS_LINE_4, CITY, COUNTY_CODE, [STATE], ZIP_CODE, COUNTRY_CODE, REASON, ADDRESS_STYLE_ID, 
	SPECIAL_OPTIONS, ENTRY_LOGIN_NAME, DATE_ENTERED, TIME_ENTERED, IN_USE, EXTERNAL_SOURCE, CREATED_BY, CREATED_TS, UPDATED_BY, UPDATED_TS
FROM CTE WITH (NOLOCK)
WHERE Seq = 1

GO

