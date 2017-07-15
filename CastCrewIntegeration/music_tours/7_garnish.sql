IF Object_id('tempdb..#zz_garish') IS NOT NULL
  DROP TABLE #zz_garish;

DELETE FROM dbo.garnish;

SELECT empl.SSN                                         AS ssn,
       CASE
         WHEN loc.Fed_Id IS NOT NULL THEN Concat(Substring(loc.Fed_Id, 0, 3), '-', Substring(loc.Fed_Id, 3, Len(loc.Fed_Id)))
         ELSE NULL
       END                                              AS tax_id_number,
       Cast(Dense_rank()
              OVER(
                PARTITION BY garn.Eor_Employee_Id
                ORDER BY garn.Priority) AS VARCHAR(2))  AS garn_number,
       garn.Employee_Ganishment_Description             AS Employee_Ganishment_Description,
       pt.Garnishment_Type,
       Cast('' AS VARCHAR(8))                           AS pay_code,
       'GROSS'                                          AS basis_type,
       garn.Priority                                    AS garn_priority,
       garn.Amt_Due                                     AS garnish_amount,
       garn.Min_Wage_Multiplier                         AS limit_amount,/*to be discussed on how to get state min wage multiplier*/
       garn.Pay_Cycle                                   AS limit_frequency,
       NULL                                             AS min_limit_amount,
       NULL                                             AS allow_percent,
       garn.Pay_Period_Exempt_Amt                       AS weekly_exemption,
       NULL                                             AS add_weekly_exm,
       garn.Ccpa_Max                                    AS max_total_pcnt,
       CASE WHEN COALESCE(garn.Expiry_Date, '') != '' THEN 'Y' ELSE 'N' END AS deduct_from_bal,
       NULL                                             AS remaining_gbal,
       NULL                                             AS comments,
       garn.Pr_Vendor_Id                                AS vendor_id,
       CASE WHEN garn.Is_Active = 1   THEN 'R' ELSE NULL END AS release_code,
       CASE
         WHEN garn.Expiry_Date IS NOT NULL THEN Upper(Format(garn.Expiry_Date, 'MM/dd/yyyy'))
         ELSE NULL
       END                                              AS release_date,
       garn.Case_Identifier                             AS case_number,
       Upper(Format(garn.Effective_Date, 'MM/dd/yyyy')) AS effective_date,
       CASE WHEN COALESCE(garn.Expiry_Date, '') != '' THEN  
		  UPPER(Format(garn.Expiry_Date, 'MM/dd/yyyy')) ELSE NULL END AS ending_date,
       NULL                                             AS production_comp,
       NULL                                             AS producer_number,
       NULL                                             AS client_number,
       NULL                                             AS payroll_company,
       NULL                                             AS special_options,
       usr.User_Id                                      AS entry_login_name,
       Upper(Format(garn.Created_On, 'MM/dd/yyyy'))     AS DATE_ENTERED,
       Upper(Format(garn.Created_On, 'hh:mm'))          AS TIME_ENTERED,
       0                                                AS in_use
	  
INTO   #zz_garish
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master empm
       JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                                           AND emp.Is_Deleted = 0
       JOIN dbo.employee empl ON Replace(empl.SSN, '-', '') = empm.SSN
       JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Garnishment garn ON garn.Eor_Employee_Id = emp.Eor_Employee_Id
                                                        AND garn.Is_Deleted = 0
                                                        AND garn.Pay_Cycle = emp.Pay_Frequency
       JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Garnishment_Type pt ON pt.Garnishment_Type_Id = garn.Garnishment_Type_Id
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                                                     AND loc.Is_Deleted = 0
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Sys_Security_User usr ON usr.Security_User_Id = garn.Updated_By
-- WHERE  garn.Is_Active = 1
ORDER  BY ssn;

UPDATE #zz_garish
SET    pay_code = CASE
                    WHEN Garnishment_Type = 'SUPPORT'
                         AND garn_number = 1 THEN 'GARNCS'
                    WHEN Garnishment_Type = 'SUPPORT' THEN Concat('GARNCS', garn_number)
                    WHEN Garnishment_Type = 'STATE'
                         AND garn_number = 1 THEN 'GARNST'
                    WHEN Garnishment_Type = 'STATE' THEN 'GARNST2'
                    WHEN Garnishment_Type = 'IRS_LEVY' THEN 'GARNIRS'
                    WHEN Garnishment_Type = 'OTHERS' THEN 'GARNEDU2'
                    ELSE NULL
                  END;

INSERT INTO dbo.garnish
            (SSN,
             TAX_ID_NUMBER,
             PAY_CODE,
             BASIS_TYPE,
             GARN_PRIORITY,
             GARNISH_AMOUNT,
             LIMIT_AMOUNT,
             LIMIT_FREQUENCY,
             MIN_LIMIT_AMOUNT,
             ALLOW_PERCENT,
             WEEKLY_EXEMPTION,
             ADD_WEEKLY_EXM,
             MAX_TOTAL_PCNT,
             DEDUCT_FROM_BAL,
             REMAINING_GBAL,
             COMMENTS,
             VENDOR_ID,
             RELEASE_CODE,
             RELEASE_DATE,
             CASE_NUMBER,
             EFFECTIVE_DATE,
             ENDING_DATE,
             PRODUCTION_COMP,
             PRODUCER_NUMBER,
             CLIENT_NUMBER,
             PAYROLL_COMPANY,
             SPECIAL_OPTIONS,
             ENTRY_LOGIN_NAME,
             DATE_ENTERED,
             TIME_ENTERED,
             IN_USE)
SELECT SSN,
       TAX_ID_NUMBER,
       PAY_CODE,
       BASIS_TYPE,
       GARN_PRIORITY,
       GARNISH_AMOUNT,
       LIMIT_AMOUNT,
       LIMIT_FREQUENCY,
       MIN_LIMIT_AMOUNT,
       ALLOW_PERCENT,
       WEEKLY_EXEMPTION,
       ADD_WEEKLY_EXM,
       MAX_TOTAL_PCNT,
       DEDUCT_FROM_BAL,
       REMAINING_GBAL,
       ''     AS COMMENTS,
       VENDOR_ID,
       RELEASE_CODE,
       RELEASE_DATE,
       CASE_NUMBER,
       EFFECTIVE_DATE,
       ENDING_DATE,
       PRODUCTION_COMP,
       PRODUCER_NUMBER,
       CLIENT_NUMBER,
       PAYROLL_COMPANY,
       SPECIAL_OPTIONS,
       'caps' AS ENTRY_LOGIN_NAME,
       DATE_ENTERED,
       TIME_ENTERED,
       IN_USE
FROM   #zz_garish
-- SELECT MAX(LEN(CASE_NUMBER)) FROM #zz_garish