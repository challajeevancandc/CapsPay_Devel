IF Object_id('tempdb..#zz_corp') IS NOT NULL
  DROP TABLE #zz_corp;
  
DELETE FROM dbo.corp;

SELECT DISTINCT
       CONCAT(SUBSTRING(loc.Fed_Id, 0, 3), '-',  SUBSTRING(loc.Fed_Id, 3, LEN(loc.Fed_Id)))                      AS tax_id_number,
       loc.Corp_Name                    AS NAME,
       loc.Addr_Line_1                  AS address_line_1,
       COALESCE(loc.Addr_Line_2, '')                  AS address_line_2,
       NULL                             AS address_line_3,
       NULL                             AS address_line_4,
       loc.City                         AS city,
       loc.State                        AS state,
       loc.Zip                          AS zip_code,
       NULL                             AS resident_county,
       NULL                             AS tax_county,
       loc.Country                      AS country_code,
       NULL                             AS tax_city,
       NULL                             AS phone_number,
       ''                             AS comments,
       NULL                             AS date_w9_received,
       NULL                             AS indemnification,
       NULL                             AS last_name_change,
       Iif(loc.Is_Active = 1, 'A', 'I') AS corp_status,
       NULL                             AS status_date,
       NULL                             AS ten99_name,
       NULL                             AS ten99_address_1,
       NULL                             AS ten99_address_2,
       NULL                             AS ten99_address_3,
       NULL                             AS ten99_address_4,
       NULL                             AS ten99_city,
       NULL                             AS ten99_county,
       NULL                             AS ten99_state,
       NULL                             AS ten99_zip_code,
       NULL                             AS ten99_country,
       NULL                             AS foreign_corp,
       NULL                             AS no_fso_on_check,
       NULL                             AS address_style_id,
       NULL                             AS last_garnish,
       NULL                             AS oth_tax_id,
       NULL                             AS national_tax_id,
       NULL                             AS home_country,
       NULL                             AS special_options,
       'caps'                      AS entry_login_name,
       Upper(Format(loc.Updated_On, 'MM/dd/yyyy'))     AS DATE_ENTERED,
       Upper(Format(loc.Updated_On, 'hh:mm'))         AS TIME_ENTERED,
       0                             AS in_use
INTO #zz_corp
FROM   CapsPay.Eo_Eor_Employee_Master empm
	  JOIN dbo.employee empl ON Replace(empl.SSN, '-', '') = empm.SSN
       JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                                           AND emp.Is_Deleted = 0
       JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                                                AND loc.Is_Deleted = 0
WHERE LEN(loc.Corp_Name) <= 40
AND LEN(loc.Addr_Line_1) <= 30
AND LEN(loc.Addr_Line_2) <= 30
AND LEN(loc.City) <= 20
AND LEN(loc.Zip) <= 10
AND LEN(tax_id_number) <= 10


;

--SELECT * FROM #zz_corp;

--SELECT MAX(LEN(t1.tax_id_number)) AS  tax_id_number, 
--MAX(LEN(name)) AS name,
--MAX(LEN(t1.address_line_1)) AS address_line_1,
--MAX(LEN(t1.address_line_2)) AS address_line_2,
--MAX(LEN(t1.city)) AS city,
--MAX(LEN(t1.state)) AS state,
--MAX(LEN(t1.country_code)) AS country_code,
--MAX(LEN(t1.zip_code)) AS zip_code,
--MAX(LEN(t1.corp_status)) AS corp_status,
--MAX(LEN(DATE_ENTERED)) AS DATE_ENTERED,
--MAX(LEN(TIME_ENTERED)) AS TIME_ENTERED

--FROM #zz_corp t1;


INSERT INTO dbo.corp
        ( TAX_ID_NUMBER,
          NAME,
          ADDRESS_LINE_1,
          ADDRESS_LINE_2,
          ADDRESS_LINE_3,
          ADDRESS_LINE_4,
          CITY,
          STATE,
          ZIP_CODE,
          RESIDENT_COUNTY,
          TAX_COUNTY,
          COUNTRY_CODE,
          TAX_CITY,
          PHONE_NUMBER,
          COMMENTS,
          DATE_W9_RECEIVED,
          INDEMNIFICATION,
          LAST_NAME_CHANGE,
          CORP_STATUS,
          STATUS_DATE,
          TEN99_NAME,
          TEN99_ADDRESS_1,
          TEN99_ADDRESS_2,
          TEN99_ADDRESS_3,
          TEN99_ADDRESS_4,
          TEN99_CITY,
          TEN99_COUNTY,
          TEN99_STATE,
          TEN99_ZIP_CODE,
          TEN99_COUNTRY,
          FOREIGN_CORP,
          NO_FSO_ON_CHECK,
          ADDRESS_STYLE_ID,
          LAST_GARNISH,
          OTH_TAX_ID,
          NATIONAL_TAX_ID,
          HOME_COUNTRY,
          SPECIAL_OPTIONS,
          ENTRY_LOGIN_NAME,
          DATE_ENTERED,
          TIME_ENTERED,
          IN_USE
        )
SELECT TAX_ID_NUMBER,
          NAME,
          ADDRESS_LINE_1,
          ADDRESS_LINE_2,
          ADDRESS_LINE_3,
          ADDRESS_LINE_4,
          CITY,
          STATE,
          ZIP_CODE,
          RESIDENT_COUNTY,
          TAX_COUNTY,
          COUNTRY_CODE,
          TAX_CITY,
          PHONE_NUMBER,
          COMMENTS,
          DATE_W9_RECEIVED,
          INDEMNIFICATION,
          LAST_NAME_CHANGE,
          CORP_STATUS,
          STATUS_DATE,
          TEN99_NAME,
          TEN99_ADDRESS_1,
          TEN99_ADDRESS_2,
          TEN99_ADDRESS_3,
          TEN99_ADDRESS_4,
          TEN99_CITY,
          TEN99_COUNTY,
          TEN99_STATE,
          TEN99_ZIP_CODE,
          TEN99_COUNTRY,
          FOREIGN_CORP,
          NO_FSO_ON_CHECK,
          ADDRESS_STYLE_ID,
          LAST_GARNISH,
          OTH_TAX_ID,
          NATIONAL_TAX_ID,
          HOME_COUNTRY,
          SPECIAL_OPTIONS,
          ENTRY_LOGIN_NAME,
          DATE_ENTERED,
          TIME_ENTERED,
          IN_USE FROM #zz_corp