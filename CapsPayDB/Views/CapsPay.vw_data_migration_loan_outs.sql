--SELECT * FROM CapsPay.vw_data_migration_loan_outs 
--SELECT * FROM CapsPay.vw_data_migration_loan_outs where TAX_ID_NUMBER = '92-1832325' -- in ('00-0185785', '00-0648061', '00-0356721')
--SELECT * FROM CapsPay.vw_data_migration_loan_outs where Eor_Employee_Id = 602439
--SELECT * FROM CapsPay.vw_data_migration_loan_outs where Eor_Loan_Out_Corp_Id = 22305
--select * from CapsPay.Eo_Eor_Loan_Out_Corp where Eor_Loan_Out_Corp_Id = 15743
--select * from CapsPay.Eo_Eor_Employee where Eor_Loan_Out_Corp_Id = 15743  
--SELECT Eor_Loan_Out_Corp_Id, count(*) FROM [CapsPay].[vw_data_migration_loan_outs] 
--group by Eor_Loan_Out_Corp_Id
--having count(*) > 1

CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_loan_outs]
AS

WITH CTE AS (
	SELECT DISTINCT 
		--epm.SSN,
		A.Eor_Loan_Out_Corp_Id,
		CONCAT(LEFT(A.Fed_Id, 2), '-', RIGHT(A.Fed_Id, 7)) as TAX_ID_NUMBER,
		LEFT(A.Corp_Name, 40) as [NAME],
		LEFT(A.Addr_Line_1, 30) as ADDRESS_LINE_1,
		LEFT(A.Addr_Line_2, 30) as ADDRESS_LINE_2,
		NULL as ADDRESS_LINE_3,
		NULL as ADDRESS_LINE_4,
		A.City as CITY,
		A.State as [STATE],
		A.Zip as ZIP_CODE, 
		NULL as RESIDENT_COUNTY,
		NULL as TAX_COUNTY,
		A.Country as COUNTRY_CODE,
		NULL as TAX_CITY,
		NULL as PHONE_NUMBER,
		NULL as COMMENTS,
		CONVERT(DATE, P.Last_W9_Verified_Date) as DATE_W9_RECEIVED,  --corp could be duplicated where multiple employees use the same corp, get the latest one
		NULL as INDEMNIFICATION,
		NULL as LAST_NAME_CHANGE,
		'A' as CORP_STATUS,
		NULL as STATUS_DATE,
		NULL as TEN99_NAME,
		NULL as TEN99_ADDRESS_1,
		NULL as TEN99_ADDRESS_2,
		NULL as TEN99_ADDRESS_3,
		NULL as TEN99_ADDRESS_4,
		NULL as TEN99_CITY,
		NULL as TEN99_COUNTY,
		NULL as TEN99_STATE,
		NULL as TEN99_ZIP_CODE,
		NULL as TEN99_COUNTRY,
		CASE 
			--WHEN P.Corporation_Type_Id = 'C' THEN 'N'		--Corp
			--WHEN P.Corporation_Type_Id = 'L' THEN 'N'		--LLC
			--WHEN P.Corporation_Type_Id = 'S' THEN 'N'		--S-Corp
			--WHEN P.Corporation_Type_Id = 'P' THEN 'N'		--Limit Part
			--WHEN P.Corporation_Type_Id = 'K' THEN 'N'		--LLC Part
			WHEN P.Corporation_Type_Id IN ('C', 'L', 'S', 'P', 'K') THEN 'N'
			ELSE 'Y'
		END as FOREIGN_CORP,
		'N' as NO_FSO_ON_CHECK,
		NULL as ADDRESS_STYLE_ID,
		NULL as LAST_GARNISH,
		NULL as OTH_TAX_ID,
		NULL as NATIONAL_TAX_ID,
		A.Country as HOME_COUNTRY,
		NULL as SPECIAL_OPTIONS,
		NULL as ENTRY_LOGIN_NAME,
		CONVERT(DATE, GETDATE()) as DATE_ENTERED,
		CONVERT(VARCHAR(8), GETDATE(), 108) as TIME_ENTERED,
		NULL as IN_USE,
		'CAPS' as EXTERNAL_SOURCE,
		'CAPS' as CREATED_BY,
		GETDATE() as CREATED_TS,
		NULL as UPDATED_BY,
		NULL as UPDATED_TS,
		NULL as LOI_DATE,	--CONVERT(DATE, P.LOI_Received_Date) 
		NULL as LOI_STATUS,  --CASE WHEN CONVERT(DATE, P.LOI_Expiry_Date) < CONVERT(DATE, GETDATE()) THEN 'Expired' ELSE 'Active' END 
		ROW_NUMBER() OVER (PARTITION BY A.Eor_Loan_Out_Corp_Id ORDER BY P.Last_W9_Verified_Date desc) AS Seq  -- get theemployee record with the latest  per state
	FROM CapsPay.Eo_Eor_Loan_Out_Corp A WITH (NOLOCK)
	INNER JOIN CapsPay.Eo_Eor_Employee P WITH (NOLOCK) ON P.Eor_Loan_Out_Corp_Id = A.Eor_Loan_Out_Corp_Id AND P.Is_Deleted = 0 AND P.Status = 'A'
	--INNER JOIN CapsPay.Eo_Eor_Employee_Master epm WITH (NOLOCK) on epm.Eor_Employee_Master_Id = P.Eor_Employee_Master_Id
	INNER JOIN CapsPay.Aa_Employee_Type T WITH (NOLOCK) ON T.Employee_Type_Id = P.Employee_Type_Id AND T.Is_Deleted = 0
	LEFT JOIN CapsPay.Eo_Eor_Employee_Address D WITH (NOLOCK) ON D.Eor_Employee_Id = P.Eor_Employee_Id AND D.Addr_Type = 'P' AND D.Is_Latest = 1 AND D.Is_Deleted = 0 
	--LEFT JOIN CapsPay.Su_Text st WITH (NOLOCK) ON st.Parent_Key = P.Eor_Employee_Id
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
		AND A.Is_Active = 1
		AND prod.Product_Line in ('ff','tv','ott')	-- FTVS
		AND cli.Am_Customer_Num NOT IN ('TEST01','ANON01','CMSP02','HUNG01','PULC01','RADM01','RSAU01')
		AND proj.Proj_Name not like '%TEST%'
		AND cli.Is_Active = 1
		AND proj.Is_Active = 1
		AND ps.Pay_Year >= 2023
		AND ISNULL(pmt.Payment_Status, '') not in ('V')  -- not voided
	--GROUP BY
	--	A.Eor_Loan_Out_Corp_Id,
	--	A.Fed_Id,
	--	A.Corp_Name,
	--	A.Addr_Line_1,
	--	A.Addr_Line_2,
	--	A.City,
	--	A.State,
	--	a.Zip,
	--	A.Country,
	--	P.Corporation_Type_Id
)

SELECT Eor_Loan_Out_Corp_Id, TAX_ID_NUMBER, [NAME], ADDRESS_LINE_1, ADDRESS_LINE_2, ADDRESS_LINE_3, ADDRESS_LINE_4, CITY, [STATE], ZIP_CODE, RESIDENT_COUNTY, TAX_COUNTY, COUNTRY_CODE, TAX_CITY, PHONE_NUMBER, COMMENTS, DATE_W9_RECEIVED,
	INDEMNIFICATION, LAST_NAME_CHANGE, CORP_STATUS, STATUS_DATE, TEN99_NAME, TEN99_ADDRESS_1, TEN99_ADDRESS_2, TEN99_ADDRESS_3, TEN99_ADDRESS_4, TEN99_CITY, TEN99_COUNTY, TEN99_STATE, TEN99_ZIP_CODE, TEN99_COUNTRY,
	FOREIGN_CORP, NO_FSO_ON_CHECK,  ADDRESS_STYLE_ID, LAST_GARNISH, OTH_TAX_ID, NATIONAL_TAX_ID, HOME_COUNTRY, SPECIAL_OPTIONS, ENTRY_LOGIN_NAME, DATE_ENTERED, TIME_ENTERED, IN_USE, EXTERNAL_SOURCE, CREATED_BY,
	CREATED_TS, UPDATED_BY, UPDATED_TS, LOI_DATE, LOI_STATUS
FROM CTE WITH (NOLOCK) 
WHERE Seq = 1

GO

