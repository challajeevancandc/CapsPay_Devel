DELETE FROM dbo.empdd;


SELECT Client_Id, Client_Name, CC_ProdCo
INTO #zz_client_prod_co
FROM   CapsPay.Cl_Client
WHERE  Client_Id IN (SELECT DISTINCT Client_Parent_Id
                     FROM   CapsPay.Cl_Client
                     WHERE  Eor_Id = 3
                            AND Is_Deleted = 0)
       AND Eor_Id = 3
       AND Is_Deleted = 0; 


SELECT * FROM #zz_client_prod_co
WHERE CC_ProdCo IS NOT NULL

INSERT INTO dbo.empdd
        ( SSN,
          ABA_NUMBER,
          DFI_ACCOUNT_NUM,
          ACTIVATION_DATE,
          EXPIRATION_DATE,
          PRODUCTION_COMP,
          PROJECT_NUMBER,
          DIRECT_DEPOSIT,
          DD_DELIVERY_METH,
          PAY_CODE,
          ACCOUNT_TYPE,
          FLAT_AMOUNT,
          RATE,
          PAYROLL_COMPANY,
          DEAL_MEMO_NUMBER,
          FOR_CORPS,
          TAX_ID_NUMBER,
          PRODUCER_NUMBER,
          DD_ACCOUNT_NUM,
          DD_BANK_CODE,
          ACCOUNT_NAME,
          BUILDING_SOC_REF,
          SPECIAL_OPTIONS,
          ENTRY_LOGIN_NAME,
          DATE_ENTERED,
          TIME_ENTERED,
          IN_USE
        )
SELECT 
	  emp.ssn AS SSN,
       eop.Bank_Route AS ABA_NUMBER,
       RTRIM(LTRIM(eop.Bank_Acct)) AS DFI_ACCOUNT_NUM,
       NULL AS ACTIVATION_DATE,
       NULL AS EXPIRATION_DATE,
       t1.CC_ProdCo AS PRODUCTION_COMP,
       NULL AS PROJECT_NUMBER,
       'Y' AS DIRECT_DEPOSIT,
       NULL AS DD_DELIVERY_METH,
       NULL AS PAY_CODE,
	  CASE WHEN eop.Acct_Type IS NULL OR eop.Acct_Type = '' THEN 'C' 
	       ELSE eop.Acct_Type
       END  AS  ACCOUNT_TYPE,
	  CASE WHEN eop.Limit_Amount > 999999.99 THEN 999999.99 ELSE eop.Limit_Amount END AS FLAT_AMOUNT,
       100 AS RATE,
       CASE WHEN eo.Eor_Id = 1 THEN 'CAPS' ELSE 'PAI' END AS PAYROLL_COMPANY,
       NULL AS DEAL_MEMO_NUMBER,
       NULL AS FOR_CORPS,
       NULL AS TAX_ID_NUMBER,
       NULL AS PRODUCER_NUMBER,
       NULL AS DD_ACCOUNT_NUM,
       NULL AS DD_BANK_CODE,
       NULL AS ACCOUNT_NAME,
       NULL AS BUILDING_SOC_REF,
       NULL AS SPECIAL_OPTIONS,
       'caps' AS ENTRY_LOGIN_NAME,
       UPPER(FORMAT(eop.Created_On, 'dd-MMM-yy'))     AS DATE_ENTERED,
	  UPPER(FORMAT(eop.Created_On, 'hh:mm'))           AS TIME_ENTERED, 
       0 AS IN_USE
FROM CapsPay.Eo_Eor_Employee_Master emast
INNER JOIN CapsPay.Eo_Eor_Employee eo ON eo.Eor_Employee_Master_Id = emast.Eor_Employee_Master_Id
INNER JOIN CapsPay.Eo_Eor_Employee_Payment eop ON eop.Eor_Employee_Id = eo.Eor_Employee_Id
INNER JOIN dbo.employee emp ON emast.SSN = REPLACE(emp.ssn, '-', '')
CROSS APPLY #zz_client_prod_co t1 
WHERE emast.Is_Deleted = 0
AND eo.Is_Deleted = 0
AND eop.Is_Deleted = 0
AND eop.Is_Deleted  = 0
AND LEN(eop.Bank_Acct) < 17
--AND emast.SSN = '561699154'
;



--SELECT * FROM dbo.empdd;