--select * from [CapsPay].[vw_data_migration_employees] where Tax_ID_Number is not null
--check for duplicates
--SELECT SSN, count(*) FROM [CapsPay].[vw_data_migration_employees] 
--group by SSN
--having count(*) > 1
--SELECT SSN, Eor_Employee_Master_ID, TAX_ID_Number FROM [CapsPay].[vw_data_migration_employees] where SSN in ('487-23-4976') --('194-43-3770')
--select * from [CapsPay].[vw_data_migration_employees] where Tax_ID_Number = '44-4060396'
--SELECT Eor_Employee_Master_Id, RIGHT(SSN, 4) as SSN, Name, Birth_date, Middle_Initial FROM [CapsPay].[vw_data_migration_employees] where LEN(Middle_Initial) > 1
--select * from CapsPay.Eo_Eor_Employee_Master where Eor_Employee_Master_Id in (1885537, 2083832)
--select * from CapsPay.Eo_Eor_Employee_Master where ssn = '15499788'
--update CapsPay.Eo_Eor_Employee_Master set ssn = '15499788' where Eor_Employee_Master_Id = 2083832

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_employees]
AS

WITH CTE AS (
	SELECT *, ROW_NUMBER() OVER (PARTITION BY SSN ORDER BY TAX_ID_NUMBER desc, Eor_Employee_Id desc) AS Seq   --there could be multiple records per SSN due to eor_employees being setup in CAPS and PAI, make sure to return the record with the tax ID if the corp is also paid
	FROM (
	SELECT DISTINCT 
		--A.SSN,
		A.Eor_Employee_Master_Id,
		P.Eor_Employee_Id,
		CONCAT(LEFT(A.SSN,3),'-',SUBSTRING(A.SSN,4,2),'-',RIGHT(A.SSN,4)) as SSN,
		LEFT(ISNULL(A.Last_Name, '') +', ' + ISNULL(A.First_Name, ''), 30) as [NAME],	-- PRUS format: Last, First but only the first 30-char
		D.Addr_Line_1 as ADDRESS_LINE_1,
		D.Addr_Line_2 as ADDRESS_LINE_2,
		NULL as ADDRESS_LINE_3,
		NULL as ADDRESS_LINE_4,
		D.City as CITY,
		D.State as [STATE],
		D.Zip as ZIP,
		null as RESIDENT_COUNTY,
		NULL as TAX_COUNTY, 
		NULL as COUNTRY_CODE,	--D.Country
		NULL as FOREIGN_PROVINCE,
		CASE
			WHEN LEN(ISNULL(A.Phone1, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(A.Phone1, ''),1,3),') ', SUBSTRING(ISNULL(A.Phone1, ''),4,3),'-', SUBSTRING(ISNULL(A.Phone1, ''),7,4)) 
			WHEN LEN(ISNULL(A.Phone1, '')) BETWEEN 4 AND 9 THEN ISNULL(A.Phone1, '')
			ELSE ''
		END as HOME_PHONE,
		CASE
			WHEN LEN(ISNULL(A.Phone2, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(A.Phone2, ''),1,3),') ', SUBSTRING(ISNULL(A.Phone2, ''),4,3),'-', SUBSTRING(ISNULL(A.Phone2, ''),7,4)) 
			WHEN LEN(ISNULL(A.Phone2, '')) BETWEEN 4 AND 9 THEN ISNULL(A.Phone2, '')
			ELSE ''
		END as MOBILE_PHONE,
		NULL as COMMENTS,
		NULL as OVER_PAYMENT,
		NULL as OVERPAY_HISTORY,
		FORMAT(CAST(A.Birth_Date AS DATE), 'yyyy-MM-dd') as BIRTH_DATE,
		D.Country as HOME_COUNTRY,
		D.State as HOME_STATE,
		D.City HOME_CITY,
		NULL as HOME_SUB_DIV_TYP,
		NULL as HOME_SUB_DIV_COD,
		CASE WHEN P.Status = 'N' THEN 'Y' ELSE 'N' END as LOCK_OUT,   --Do Not Use
		--CASE
		--	WHEN ISNULL(I.Federal_FilingStatus_ID, 0) = 1 THEN 'S' -- Single
		--	WHEN ISNULL(I.Federal_FilingStatus_ID, 0) = 2 THEN 'M' -- Maried
		--	WHEN ISNULL(I.Federal_FilingStatus_ID, 0) = 3 THEN 'H' -- Head of Household
		--	ELSE ''
		--END 
		NULL as MARITAL_STATUS,
		CASE
			WHEN ISNULL(A.Gender,'') = '' THEN 'N'
			WHEN A.Gender = 'U' THEN 'N'
			ELSE A.Gender
		END as SEX,
		CASE 
			WHEN A.Ethnicity = 'A' THEN 'AS'
			WHEN A.Ethnicity = 'B' THEN 'B'
			WHEN A.Ethnicity = 'W' THEN 'WH'
			WHEN A.Ethnicity = 'H' THEN 'H'
			WHEN A.Ethnicity = 'I' THEN 'AN'
			WHEN A.Ethnicity = 'M' THEN 'TW'
			WHEN A.Ethnicity = 'C' THEN 'NG'
			WHEN A.Ethnicity = 'P' THEN 'AP'
			--WHEN A.Ethnicity = 'O' THEN 'U'  --OTHER??
			--WHEN A.Ethnicity = 'T' THEN '??'  --??
			--WHEN A.Ethnicity = 631 THEN 'U'
			ELSE 'U'
		END as ETHNIC_CODE,
		NULL as LAST_DEALMEMO,
		NULL as LAST_ADDRESS,
		NULL as DIRECT_DEPOSIT,
		NULL as DD_DELIVERY_METH,
		CONVERT(DATE, MAX(W4.Effective_Date)) as DATE_I9_RECEIVED,	--FORMAT(CAST(I.I9OriginalDate AS DATE), 'yyyy-MM-dd') as DATE_I9_RECEIVED,  -- what to do if there are 2 W4s one for each company
		NULL as I9_END_DATE,		--FORMAT(CAST(I.I9ExpirationDate AS DATE), 'yyyy-MM-dd') as I9_END_DATE,
		NULL as INDEMNIFICATION,
		'N' as LOCK_EXEMPTIONS,
		NULL as TAX_ID_NUMBER, 
		NULL as AGENT_NUMBER,
		NULL as ADDRESS_NUMBER,
		NULL as LAST_NAME_CHANGE,
		NULL as BAL_FWD_OVERPAY,
		NULL as INTERNAL_OVERPAY,
		NULL as BAL_FWD_IOVER,
		A.Last_Name as LAST_NAME,
		A.First_Name as FIRST_NAME,
		LEFT(A.Middle_Initial, 1) as MIDDLE_INITIAL,
		NULL as TITLE,
		NULL as W2_NAME,		--C.LastNameOrTag  + ', ' + C.FirstName 
		NULL as W2_ADDRESS_1,	--D.AddressLine1
		NULL as W2_ADDRESS_2,	--D.AddressLine2
		NULL as W2_ADDRESS_3,	--D.AddressLine3
		NULL as W2_ADDRESS_4,
		NULL as W2_CITY,		--F.CityName
		NULL as W2_COUNTY_CODE,	--J.CountryCode
		NULL as W2_STATE,		--G.StateProvCode
		NULL as W2_ZIP_CODE,	--F.ZipCode
		NULL as W2_COUNTRY,		--J.CountryName
		CASE WHEN A.Citizen_Status = 'C' THEN 'N' ELSE NULL END as I9_STATUS,
		'N' as TAX_AS_RESIDENT,
		NULL as GST_NUMBER,
		NULL as DATE_GST_ENTERED,
		NULL as DEDUCT_GST,
		NULL as GST_YEAR_END,
		NULL as LAST_ADDR_CHANGE,
		CASE
			WHEN A.Citizen_Status = 'A' THEN 'F'   -- NRA
			--WHEN ISNULL(T.IsResident, -1) = 0 THEN 'N'
			--WHEN ISNULL(P.Employee_Type_Id, 0) IN (9, 10, 27) THEN 'R'  --Force these payee types to be residents, for C&C even though their is_resident flag is 0.
			--WHEN ISNULL(T.IsResident, 0) <> 0 THEN 'R'
			ELSE 'R'
		END as RESIDENT_STATUS,
		CASE WHEN P.Status = 'E' THEN 'Y' ELSE 'N' END as DECEASED,
		NULL as QST_NUMBER,
		NULL as HR_REMARK,
		NULL as ADDRESS_STYLE_ID,
		NULL as DIR_DEP_NUMBER,
		NULL as HST_NUMBER,
		NULL as LAST_PAYMENT,
		NULL as LAST_COMMGPAY,
		NULL as LAST_GARNISH,
		A.Middle_Initial as MIDDLE_NAME,
		NULL as OTH_TAX_ID,
		NULL as EMPLOYEE_ID_NUM,
		NULL as EMPLOYEE_ID_TYPE,
		NULL as FAKE_EIN,
		NULL as VALID_EIN_STATUS,
		NULL as MM_LETTER_SENT,
		NULL as MM_LETTER_NUMBER,
		NULL as DIRDEP_SCHEDULE,
 		NULL as NAME_SUFFIX,
		NULL as VERIFIED_DATE,
		NULL as VERIFIED_BY,
		A.Email EMAIL_ADDRESS,
		NULL as ORIGINAL_SSN,
		NULL as SSN_CHANGE_DATE,
		NULL as ATTRIBUTE,
		'N' as SEPARATED_VET,
		NULL as DISCHARGE_DATE,
		NULL as PASSPORT_NUMBER,
		NULL as PASSPORT_EXPIRY,
		NULL as NATIONALITY,
		NULL as COUNTRY_OF_RES,
		NULL as EXPAT_STATUS,
		NULL as EEA_CITIZEN,
		NULL as PARTNER_SSN,
		NULL as PARTNER_LAST,
		NULL as PARTNER_FIRST,
		NULL as PARTNER_INITIAL,
		NULL as PARTNER_MIDDLE,
		NULL as SPECIAL_OPTIONS,
		NULL as ENTRY_LOGIN_NAME,
		CONVERT(DATE, GETDATE()) as DATE_ENTERED,
		CONVERT(VARCHAR(8), GETDATE(), 108) as TIME_ENTERED,
		NULL as IN_USE,
		'CAPS' as EXTERNAL_SOURCE,
		CASE WHEN ISNULL(A.Is_Ssn_Verified, 0) = 1 THEN 'Y' ELSE 'N' END as VALID_EMPLOYEE,
		'CAPS' as CREATED_BY,
		GETDATE() as CREATED_TS,
		NULL as UPDATED_BY,
		NULL as UPDATED_TS,
 		CASE WHEN DATEDIFF(yy, A.Birth_Date, GETDATE()) <= 18 THEN 'Y' ELSE 'N' END as ON_MINORS_LIST,
		CASE WHEN A.Paystub_Notification_Opt_In = 1 THEN 'Y' ELSE 'N' END as PRINTED_CK_NOTIFY,
		CASE WHEN A.Is_Paperless_W2_Opt_In = 1 THEN 'Y' ELSE 'N' END as PAPERLESS_TAX_DOCS
	FROM CapsPay.Eo_Eor_Employee_Master A WITH (NOLOCK)
	INNER JOIN CapsPay.Eo_Eor_Employee P WITH (NOLOCK) ON P.Eor_Employee_Master_Id = A.Eor_Employee_Master_Id AND P.Is_Deleted = 0 AND P.Status = 'A' AND P.Employee_Type_Id <> 2  -- not loan-out
	--INNER JOIN CapsPay.Aa_Employee_Type T WITH (NOLOCK) ON T.Employee_Type_Id = P.Employee_Type_Id AND T.Is_Deleted = 0
	LEFT JOIN CapsPay.Eo_Eor_Employee_Address D WITH (NOLOCK) ON D.Eor_Employee_Id = P.Eor_Employee_Id AND D.Addr_Type = 'P' AND D.Is_Latest = 1 AND D.Is_Deleted = 0 
	--LEFT JOIN CapsPay.Su_Text st WITH (NOLOCK) ON st.Parent_Key = P.Eor_Employee_Id
	LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed W4 WITH (NOLOCK) ON W4.Eor_Employee_Id = P.Eor_Employee_Id AND W4.Is_Current_W4_Federal = 1 AND W4.Is_Deleted = 0
	INNER JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK) ON PS.Eor_Employee_Id = P.Eor_Employee_Id AND ps.Is_Deleted = 0
	INNER JOIN CapsPay.Ps_Payment pmt WITH (NOLOCK) ON pmt.Pay_Sheet_Id = PS.Pay_Sheet_Id AND pmt.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Invoice_Group ig WITH (NOLOCK) ON ig.Invoice_Group_Id = PS.Invoice_Group_Id AND ig.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Invoice inv WITH (NOLOCK) ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted = 0
	INNER JOIN CapsPay.Pa_Batch pb WITH (NOLOCK) ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
	INNER JOIN CapsPay.Cl_Project proj WITH (NOLOCK) ON proj.Project_Id = pb.Project_ID AND proj.Is_Deleted = 0
	INNER JOIN CapsPay.Cl_Client cli WITH (NOLOCK) ON proj.Client_Id = cli.Client_Id AND cli.Is_Deleted = 0
	INNER JOIN CapsPay.Ax_Product_Line prod WITH (NOLOCK) ON cli.Product_Line_Id = prod.Product_Line_Id AND prod.Is_Deleted = 0
	WHERE 1=1
		AND A.Is_Deleted = 0
		AND ISNULL(A.Is_Ssn_Verified, 0) = 1 --OR (A.C <> 1 AND A.SSNValidated = 0))  --?? what about foreign
		AND prod.Product_Line in ('ff','tv','ott')	-- FTVS
		AND cli.Am_Customer_Num NOT IN ('TEST01','ANON01','CMSP02','HUNG01','PULC01','RADM01','RSAU01')
		AND proj.Proj_Name not like '%TEST%'
		AND cli.Is_Active = 1
		AND proj.is_active = 1
		AND ps.Pay_Year >= 2023
		AND ISNULL(pmt.Payment_Status, '') not in ('V')  -- not voided
		--AND A.SSN = '269397577' --'194433770' --'487234976' -- --'153103407'
	GROUP BY
		A.SSN,
		A.Eor_Employee_Master_Id,
		P.Eor_Employee_Id,
		A.Last_Name ,
		A.First_Name,
		A.Middle_Initial,
		A.Birth_Date,
		A.Email,
		A.Phone1,
		A.Phone2,
		A.Ethnicity,
		A.Gender,
		A.Citizen_Status,
		A.Is_Ssn_Verified,
		--A.Updated_On,
		A.Paystub_Notification_Opt_In,
		A.Is_Paperless_W2_Opt_In,
		P.Employee_Type_Id,
		P.Status,
		D.Addr_Line_1,
		D.Addr_Line_2,
		D.Addr_Type,
		D.City,
		D.State,
		D.Zip,
		D.Country

	UNION

	--Include employees who are also paid, or only paid, as loan-outs
	SELECT DISTINCT 
		--A.SSN,
		A.Eor_Employee_Master_Id,
		P.Eor_Employee_Id,
		CONCAT(LEFT(A.SSN,3),'-',SUBSTRING(A.SSN,4,2),'-',RIGHT(A.SSN,4)) as SSN,
		LEFT(ISNULL(A.Last_Name, '') +', ' + ISNULL(A.First_Name, ''), 30) as [NAME],	-- PRUS format: Last, First but only the first 30-char
		D.Addr_Line_1 as ADDRESS_LINE_1,
		D.Addr_Line_2 as ADDRESS_LINE_2,
		NULL as ADDRESS_LINE_3,
		NULL as ADDRESS_LINE_4,
		D.City as CITY,
		D.State as [STATE],
		D.Zip as ZIP,
		null as RESIDENT_COUNTY,
		NULL as TAX_COUNTY, 
		NULL as COUNTRY_CODE,	--D.Country
		NULL as FOREIGN_PROVINCE,
		CASE
			WHEN LEN(ISNULL(A.Phone1, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(A.Phone1, ''),1,3),') ', SUBSTRING(ISNULL(A.Phone1, ''),4,3),'-', SUBSTRING(ISNULL(A.Phone1, ''),7,4)) 
			WHEN LEN(ISNULL(A.Phone1, '')) BETWEEN 4 AND 9 THEN ISNULL(A.Phone1, '')
			ELSE ''
		END as HOME_PHONE,
		CASE
			WHEN LEN(ISNULL(A.Phone2, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(A.Phone2, ''),1,3),') ', SUBSTRING(ISNULL(A.Phone2, ''),4,3),'-', SUBSTRING(ISNULL(A.Phone2, ''),7,4)) 
			WHEN LEN(ISNULL(A.Phone2, '')) BETWEEN 4 AND 9 THEN ISNULL(A.Phone2, '')
			ELSE ''
		END as MOBILE_PHONE,
		NULL as COMMENTS,
		NULL as OVER_PAYMENT,
		NULL as OVERPAY_HISTORY,
		FORMAT(CAST(A.Birth_Date AS DATE), 'yyyy-MM-dd') as BIRTH_DATE,
		D.Country as HOME_COUNTRY,
		D.State as HOME_STATE,
		D.City HOME_CITY,
		NULL as HOME_SUB_DIV_TYP,
		NULL as HOME_SUB_DIV_COD,
		CASE WHEN P.Status = 'N' THEN 'Y' ELSE 'N' END as LOCK_OUT,   --Do Not Use
		--CASE
		--	WHEN ISNULL(I.Federal_FilingStatus_ID, 0) = 1 THEN 'S' -- Single
		--	WHEN ISNULL(I.Federal_FilingStatus_ID, 0) = 2 THEN 'M' -- Maried
		--	WHEN ISNULL(I.Federal_FilingStatus_ID, 0) = 3 THEN 'H' -- Head of Household
		--	ELSE ''
		--END 
		NULL as MARITAL_STATUS,
		CASE
			WHEN ISNULL(A.Gender,'') = '' THEN 'N'
			WHEN A.Gender = 'U' THEN 'N'
			ELSE A.Gender
		END as SEX,
		CASE 
			WHEN A.Ethnicity = 'A' THEN 'AS'
			WHEN A.Ethnicity = 'B' THEN 'B'
			WHEN A.Ethnicity = 'W' THEN 'WH'
			WHEN A.Ethnicity = 'H' THEN 'H'
			WHEN A.Ethnicity = 'I' THEN 'AN'
			WHEN A.Ethnicity = 'M' THEN 'TW'
			WHEN A.Ethnicity = 'C' THEN 'NG'
			WHEN A.Ethnicity = 'P' THEN 'AP'
			--WHEN A.Ethnicity = 'O' THEN 'U'  --OTHER??
			--WHEN A.Ethnicity = 'T' THEN '??'  --??
			--WHEN A.Ethnicity = 631 THEN 'U'
			ELSE 'U'
		END as ETHNIC_CODE,
		NULL as LAST_DEALMEMO,
		NULL as LAST_ADDRESS,
		NULL as DIRECT_DEPOSIT,
		NULL as DD_DELIVERY_METH,
		CONVERT(DATE, MAX(W4.Effective_Date)) as DATE_I9_RECEIVED,	--FORMAT(CAST(I.I9OriginalDate AS DATE), 'yyyy-MM-dd') as DATE_I9_RECEIVED,  -- what to do if there are 2 W4s one for each company
		NULL as I9_END_DATE,		--FORMAT(CAST(I.I9ExpirationDate AS DATE), 'yyyy-MM-dd') as I9_END_DATE,
		NULL as INDEMNIFICATION,
		'N' as LOCK_EXEMPTIONS,
		corp.TAX_ID_NUMBER,    --if employee is also paid as corp
		NULL as AGENT_NUMBER,
		NULL as ADDRESS_NUMBER,
		NULL as LAST_NAME_CHANGE,
		NULL as BAL_FWD_OVERPAY,
		NULL as INTERNAL_OVERPAY,
		NULL as BAL_FWD_IOVER,
		A.Last_Name as LAST_NAME,
		A.First_Name as FIRST_NAME,
		LEFT(A.Middle_Initial, 1) as MIDDLE_INITIAL,
		NULL as TITLE,
		NULL as W2_NAME,		--C.LastNameOrTag  + ', ' + C.FirstName 
		NULL as W2_ADDRESS_1,	--D.AddressLine1
		NULL as W2_ADDRESS_2,	--D.AddressLine2
		NULL as W2_ADDRESS_3,	--D.AddressLine3
		NULL as W2_ADDRESS_4,
		NULL as W2_CITY,		--F.CityName
		NULL as W2_COUNTY_CODE,	--J.CountryCode
		NULL as W2_STATE,		--G.StateProvCode
		NULL as W2_ZIP_CODE,	--F.ZipCode
		NULL as W2_COUNTRY,		--J.CountryName
		CASE WHEN A.Citizen_Status = 'C' THEN 'N' ELSE NULL END as I9_STATUS,
		'N' as TAX_AS_RESIDENT,
		NULL as GST_NUMBER,
		NULL as DATE_GST_ENTERED,
		NULL as DEDUCT_GST,
		NULL as GST_YEAR_END,
		NULL as LAST_ADDR_CHANGE,
		CASE
			WHEN A.Citizen_Status = 'A' THEN 'F'   -- NRA
			--WHEN ISNULL(T.IsResident, -1) = 0 THEN 'N'
			--WHEN ISNULL(P.Employee_Type_Id, 0) IN (9, 10, 27) THEN 'R'  --Force these payee types to be residents, for C&C even though their is_resident flag is 0.
			--WHEN ISNULL(T.IsResident, 0) <> 0 THEN 'R'
			ELSE 'R'
		END as RESIDENT_STATUS,
		CASE WHEN P.Status = 'E' THEN 'Y' ELSE 'N' END as DECEASED,
		NULL as QST_NUMBER,
		NULL as HR_REMARK,
		NULL as ADDRESS_STYLE_ID,
		NULL as DIR_DEP_NUMBER,
		NULL as HST_NUMBER,
		NULL as LAST_PAYMENT,
		NULL as LAST_COMMGPAY,
		NULL as LAST_GARNISH,
		A.Middle_Initial as MIDDLE_NAME,
		NULL as OTH_TAX_ID,
		NULL as EMPLOYEE_ID_NUM,
		NULL as EMPLOYEE_ID_TYPE,
		NULL as FAKE_EIN,
		NULL as VALID_EIN_STATUS,
		NULL as MM_LETTER_SENT,
		NULL as MM_LETTER_NUMBER,
		NULL as DIRDEP_SCHEDULE,
 		NULL as NAME_SUFFIX,
		NULL as VERIFIED_DATE,
		NULL as VERIFIED_BY,
		A.Email EMAIL_ADDRESS,
		NULL as ORIGINAL_SSN,
		NULL as SSN_CHANGE_DATE,
		NULL as ATTRIBUTE,
		'N' as SEPARATED_VET,
		NULL as DISCHARGE_DATE,
		NULL as PASSPORT_NUMBER,
		NULL as PASSPORT_EXPIRY,
		NULL as NATIONALITY,
		NULL as COUNTRY_OF_RES,
		NULL as EXPAT_STATUS,
		NULL as EEA_CITIZEN,
		NULL as PARTNER_SSN,
		NULL as PARTNER_LAST,
		NULL as PARTNER_FIRST,
		NULL as PARTNER_INITIAL,
		NULL as PARTNER_MIDDLE,
		NULL as SPECIAL_OPTIONS,
		NULL as ENTRY_LOGIN_NAME,
		CONVERT(DATE, GETDATE()) as DATE_ENTERED,
		CONVERT(VARCHAR(8), GETDATE(), 108) as TIME_ENTERED,
		NULL as IN_USE,
		'CAPS' as EXTERNAL_SOURCE,
		CASE WHEN ISNULL(A.Is_Ssn_Verified, 0) = 1 THEN 'Y' ELSE 'N' END as VALID_EMPLOYEE,
		'CAPS' as CREATED_BY,
		GETDATE() as CREATED_TS,
		NULL as UPDATED_BY,
		NULL as UPDATED_TS,
 		CASE WHEN DATEDIFF(yy, A.Birth_Date, GETDATE()) <= 18 THEN 'Y' ELSE 'N' END as ON_MINORS_LIST,
		CASE WHEN A.Paystub_Notification_Opt_In = 1 THEN 'Y' ELSE 'N' END as PRINTED_CK_NOTIFY,
		CASE WHEN A.Is_Paperless_W2_Opt_In = 1 THEN 'Y' ELSE 'N' END as PAPERLESS_TAX_DOCS
	FROM CapsPay.Eo_Eor_Employee_Master A WITH (NOLOCK)
	INNER JOIN CapsPay.Eo_Eor_Employee P WITH (NOLOCK) ON P.Eor_Employee_Master_Id = A.Eor_Employee_Master_Id AND P.Is_Deleted = 0 AND P.Status = 'A' --AND P.Employee_Type_Id <> 2  -- Capspay allows employee setup with loan-out only (no W2)
	--INNER JOIN CapsPay.Aa_Employee_Type T WITH (NOLOCK) ON T.Employee_Type_Id = P.Employee_Type_Id AND T.Is_Deleted = 0
	LEFT JOIN CapsPay.Eo_Eor_Employee_Address D WITH (NOLOCK) ON D.Eor_Employee_Id = P.Eor_Employee_Id AND D.Addr_Type = 'P' AND D.Is_Latest = 1 AND D.Is_Deleted = 0 
	LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed W4 WITH (NOLOCK) ON W4.Eor_Employee_Id = P.Eor_Employee_Id AND W4.Is_Current_W4_Federal = 1 AND W4.Is_Deleted = 0
	INNER JOIN (	--only employee who are also paid as corp or only paid as corp
		SELECT DISTINCT empm.Eor_Employee_Master_Id, empm.SSN, lo.Eor_Loan_Out_Corp_Id, lo.TAX_ID_NUMBER 
		FROM CapsPay.vw_data_migration_loan_outs lo WITH (NOLOCK) 
		INNER JOIN CapsPay.Eo_Eor_Employee emp WITH (NOLOCK) ON emp.Eor_Loan_Out_Corp_Id = lo.Eor_Loan_Out_Corp_Id and emp.Is_Deleted = 0
		INNER JOIN CapsPay.Eo_Eor_Employee_Master empm WITH (NOLOCK) on empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id and empm.Is_Deleted = 0
		--WHERE empm.SSN = '269397577' --'487234976' 
	) corp ON corp.Eor_Employee_Master_Id = A.Eor_Employee_Master_Id --REPLACE(corp.ssn, '-', '') = A.ssn
	--WHERE A.SSN = '269397577' --'194433770' --'487234976' 
	GROUP BY
		A.SSN,
		A.Eor_Employee_Master_Id,
		P.Eor_Employee_Id,
		A.Last_Name ,
		A.First_Name,
		A.Middle_Initial,
		A.Birth_Date,
		A.Email,
		A.Phone1,
		A.Phone2,
		A.Ethnicity,
		A.Gender,
		A.Citizen_Status,
		A.Is_Ssn_Verified,
		--A.Updated_On,
		A.Paystub_Notification_Opt_In,
		A.Is_Paperless_W2_Opt_In,
		P.Employee_Type_Id,
		P.Status,
		D.Addr_Line_1,
		D.Addr_Line_2,
		D.Addr_Type,
		D.City,
		D.State,
		D.Zip,
		D.Country,
		corp.TAX_ID_NUMBER
		--st.Comment
	) X
)

SELECT [Eor_Employee_Master_Id]
      ,[SSN]
      ,[NAME]
      ,[ADDRESS_LINE_1]
      ,[ADDRESS_LINE_2]
      ,[ADDRESS_LINE_3]
      ,[ADDRESS_LINE_4]
      ,[CITY]
      ,[STATE]
      ,[ZIP]
      ,[RESIDENT_COUNTY]
      ,[TAX_COUNTY]
      ,[COUNTRY_CODE]
      ,[FOREIGN_PROVINCE]
      ,[HOME_PHONE]
      ,[MOBILE_PHONE]
      ,[COMMENTS]
      ,[OVER_PAYMENT]
      ,[OVERPAY_HISTORY]
      ,[BIRTH_DATE]
      ,[HOME_COUNTRY]
      ,[HOME_STATE]
      ,[HOME_CITY]
      ,[HOME_SUB_DIV_TYP]
      ,[HOME_SUB_DIV_COD]
      ,[LOCK_OUT]
      ,[MARITAL_STATUS]
      ,[SEX]
      ,[ETHNIC_CODE]
      ,[LAST_DEALMEMO]
      ,[LAST_ADDRESS]
      ,[DIRECT_DEPOSIT]
      ,[DD_DELIVERY_METH]
      ,[DATE_I9_RECEIVED]
      ,[I9_END_DATE]
      ,[INDEMNIFICATION]
      ,[LOCK_EXEMPTIONS]
      ,[TAX_ID_NUMBER]
      ,[AGENT_NUMBER]
      ,[ADDRESS_NUMBER]
      ,[LAST_NAME_CHANGE]
      ,[BAL_FWD_OVERPAY]
      ,[INTERNAL_OVERPAY]
      ,[BAL_FWD_IOVER]
      ,[LAST_NAME]
      ,[FIRST_NAME]
      ,[MIDDLE_INITIAL]
      ,[TITLE]
      ,[W2_NAME]
      ,[W2_ADDRESS_1]
      ,[W2_ADDRESS_2]
      ,[W2_ADDRESS_3]
      ,[W2_ADDRESS_4]
      ,[W2_CITY]
      ,[W2_COUNTY_CODE]
      ,[W2_STATE]
      ,[W2_ZIP_CODE]
      ,[W2_COUNTRY]
      ,[I9_STATUS]
      ,[TAX_AS_RESIDENT]
      ,[GST_NUMBER]
      ,[DATE_GST_ENTERED]
      ,[DEDUCT_GST]
      ,[GST_YEAR_END]
      ,[LAST_ADDR_CHANGE]
      ,[RESIDENT_STATUS]
      ,[DECEASED]
      ,[QST_NUMBER]
      ,[HR_REMARK]
      ,[ADDRESS_STYLE_ID]
      ,[DIR_DEP_NUMBER]
      ,[HST_NUMBER]
      ,[LAST_PAYMENT]
      ,[LAST_COMMGPAY]
      ,[LAST_GARNISH]
      ,[MIDDLE_NAME]
      ,[OTH_TAX_ID]
      ,[EMPLOYEE_ID_NUM]
      ,[EMPLOYEE_ID_TYPE]
      ,[FAKE_EIN]
      ,[VALID_EIN_STATUS]
      ,[MM_LETTER_SENT]
      ,[MM_LETTER_NUMBER]
      ,[DIRDEP_SCHEDULE]
      ,[NAME_SUFFIX]
      ,[VERIFIED_DATE]
      ,[VERIFIED_BY]
      ,[EMAIL_ADDRESS]
      ,[ORIGINAL_SSN]
      ,[SSN_CHANGE_DATE]
      ,[ATTRIBUTE]
      ,[SEPARATED_VET]
      ,[DISCHARGE_DATE]
      ,[PASSPORT_NUMBER]
      ,[PASSPORT_EXPIRY]
      ,[NATIONALITY]
      ,[COUNTRY_OF_RES]
      ,[EXPAT_STATUS]
      ,[EEA_CITIZEN]
      ,[PARTNER_SSN]
      ,[PARTNER_LAST]
      ,[PARTNER_FIRST]
      ,[PARTNER_INITIAL]
      ,[PARTNER_MIDDLE]
      ,[SPECIAL_OPTIONS]
      ,[ENTRY_LOGIN_NAME]
      ,[DATE_ENTERED]
      ,[TIME_ENTERED]
      ,[IN_USE]
      ,[EXTERNAL_SOURCE]
      ,[VALID_EMPLOYEE]
      ,[CREATED_BY]
      ,[CREATED_TS]
      ,[UPDATED_BY]
      ,[UPDATED_TS]
      ,[ON_MINORS_LIST]
      ,[PRINTED_CK_NOTIFY]
      ,[PAPERLESS_TAX_DOCS]
FROM CTE WITH (NOLOCK)
WHERE Seq = 1

GO