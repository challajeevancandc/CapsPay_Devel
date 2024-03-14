--SELECT * FROM CapsPay.vw_data_migration_employee_emergency_contacts where SSN in ('139-28-3081', '154-12-8191')
--SELECT * FROM CapsPay.vw_data_migration_employee_emergency_contacts where SSN like '-%'
--SELECT * FROM CapsPay.vw_data_migration_employee_emergency_contacts where Eor_Employee_Id = 602439


CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_employee_emergency_contacts]
AS

SELECT DISTINCT 
	D.SSN,
	LEFT(B.Emergency_Contact_Name, 30) as [NAME],
	B.Addr_Line_1 as address_line_1,
	B.Addr_Line_2 as address_line_2,
	NULL as address_line_3,
	NULL as address_line_4,
	B.City as city,
	NULL as county_code,
	B.State as [state],
	B.Zip as zip_code,
	B.Country as country_code,
	CASE
		WHEN LEN(ISNULL(B.Home_Phone, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(B.Home_Phone, ''),1,3),') ', SUBSTRING(ISNULL(B.Home_Phone, ''),4,3),'-', SUBSTRING(ISNULL(B.Home_Phone, ''),7,4)) 
		WHEN LEN(ISNULL(B.Home_Phone, '')) BETWEEN 4 AND 9 THEN ISNULL(B.Home_Phone, '')
		ELSE ''
	END as HOME_PHONE,
	B.Day_Phone as DAY_NUMBER,
	CASE
		WHEN LEN(ISNULL(B.Mobile_Phone, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(B.Mobile_Phone, ''),1,3),') ', SUBSTRING(ISNULL(B.Mobile_Phone, ''),4,3),'-', SUBSTRING(ISNULL(B.Mobile_Phone, ''),7,4)) 
		WHEN LEN(ISNULL(B.Mobile_Phone, '')) BETWEEN 4 AND 9 THEN ISNULL(B.Mobile_Phone, '')
		ELSE ''
	END as CELL_NUMBER,
	B.Relationship,
	NULL as special_options,
	NULL as entry_login_name,
	CONVERT(DATE, GETDATE()) as date_entered, --FORMAT(CAST(B.CreatedDate AS DATE), 'yyyy-MM-dd') as date_entered,  
	CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered, --CONVERT(VARCHAR(8), B.CreatedDate, 108) as time_entered,
	NULL as in_use,
	--'CAPS' as external_source,
	'CAPS' as created_by,
	GETDATE() as created_ts,
	NULL as updated_by,
	NULL as updated_ts
FROM CapsPay.Eo_Eor_Employee_Emergency_Contact B WITH (NOLOCK)
INNER JOIN CapsPay.Eo_Eor_Employee C WITH (NOLOCK) ON C.Eor_Employee_Id = B.Eor_Employee_Id AND C.Is_Deleted = 0
INNER JOIN CapsPay.Eo_Eor_Employee_Master A WITH (NOLOCK) ON A.Eor_Employee_Master_ID = C.Eor_Employee_Master_ID AND A.Is_Deleted = 0
INNER JOIN CapsPay.vw_data_migration_employees D WITH (NOLOCK) ON D.Eor_Employee_Master_ID = A.Eor_Employee_Master_ID --REPLACE(D.SSN, '-', '') = A.SSN_SIN
WHERE 1=1
AND C.Is_Direct_Deposit = 1
AND B.Is_Deleted = 0


GO

