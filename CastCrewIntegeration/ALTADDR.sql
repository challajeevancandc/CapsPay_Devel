--altaddr 
DELETE FROM dbo.altaddr;
INSERT INTO dbo.altaddr
        ( SSN,
          ADDRESS_NUMBER,
          ADDRESS_DATE,
          NAME,
          ADDRESS_LINE_1,
          ADDRESS_LINE_2,
          ADDRESS_LINE_3,
          ADDRESS_LINE_4,
          CITY,
          COUNTY_CODE,
          STATE,
          ZIP_CODE,
          COUNTRY_CODE,
          REASON,
          ADDRESS_STYLE_ID,
          SPECIAL_OPTIONS,
          ENTRY_LOGIN_NAME,
          DATE_ENTERED,
          TIME_ENTERED,
          IN_USE
        )
SELECT
     empl.SSN AS SSN,
     1 AS ADDRESS_NUMBER,
	UPPER(FORMAT(addr.Effective_Date, 'MM/dd/yyyy')) AS ADDRESS_DATE,
     UPPER(CONCAT(empm.First_Name,', ',empm.Last_Name)) AS NAME,
     UPPER(addr.Addr_Line_1) AS ADDRESS_LINE_1,
     UPPER(addr.Addr_Line_2) AS ADDRESS_LINE_2,
     NULL AS ADDRESS_LINE_3,
     NULL AS ADDRESS_LINE_4,
     UPPER(addr.City) AS CITY,
     NULL AS COUNTY_CODE,
     UPPER(addr.State) AS STATE,
     UPPER(addr.Zip) AS ZIP_CODE,
     UPPER(addr.Country) AS COUNTRY_CODE,
     NULL AS REASON, --to be discussed
     NULL AS ADDRESS_STYLE_ID, -- to be discussed
     NULL AS SPECIAL_OPTIONS, -- to be discussed 
     'caps' AS ENTRY_LOGIN_NAME, -- to be discussed
     UPPER(FORMAT(addr.Created_On, 'MM/dd/yyyy'))     AS DATE_ENTERED,
	UPPER(FORMAT(addr.Created_On, 'hh:mm'))           AS TIME_ENTERED, 
     0 IN_USE     -- to be discussed
FROM CapsPay.Eo_Eor_Employee_Master empm
INNER JOIN dbo.employee empl ON REPLACE(empl.SSN, '-','') = empm.SSN
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = emp.Eor_Employee_Id AND addr.Is_Deleted=0
WHERE addr.Addr_Type='M' AND addr.Is_Latest = 1
AND LEN(Concat(empm.last_name, ', ', empm.first_name) ) < 30
AND LEN(addr.city) < 20
	   AND LEN(addr.Addr_Line_1) < 30
	   AND LEN(COALESCE(addr.Addr_Line_2, '')) < 30
ORDER BY SSN