DELETE FROM dbo.permded;

INSERT INTO dbo.permded
            (SSN,
             PRODUCTION_COMP,
             PROJECT_NUMBER,
             PAY_CODE,
             BASIS_TYPE,
             UNIT_TYPE,
             [PERCENT],
             FLAT_AMOUNT,
             DATE_ADDED,
             REMAINING_BAL,
             DEDUCT_FROM_BAL,
             LMT_LIMIT_ON,
             LMT_AMOUNT,
             LMT_FREQUENCY,
             LMT_USE_DAY,
             LMT_1ST_DAY,
             DEAL_MEMO_NUMBER,
             PRIORITY,
             LOAN_NUMBER,
             ORIG_BALANCE,
             EARNINGS_LIMIT,
             VENDOR_ID,
             EARNINGS_MINIMUM,
             EXPIRE_DATE,
             ACTIVATION_DATE,
             UNION_ID,
             GEO_BASIS,
             SPECIAL_OPTIONS,
             ENTRY_LOGIN_NAME,
             DATE_ENTERED,
             TIME_ENTERED,
             IN_USE)
SELECT DISTINCT emp.ssn                                             AS SSN,
                cl.CC_ProdCo                                        AS PRODUCTION_COMP,
                NULL                                                AS PROJECT_NUMBER,
                CASE
                  WHEN COALESCE(emp_ded.description, '') = 'UNION DUES - LOCAL 28' THEN 'WKD28'
                  ELSE pdt.Deduction_Type
                END                                                 AS Pay_Code,
                CASE
                  WHEN emp_ded.Calc_On = 'G' THEN 'GROSS'
                  WHEN emp_ded.Calc_On = 'D' THEN 'DAYS'
                  WHEN emp_ded.Calc_On = 'TG' THEN 'T'
                  WHEN emp_ded.Calc_On = 'PG' THEN 'T'
                  WHEN emp_ded.Calc_On = 'SG' THEN 'T'
                  WHEN emp_ded.Calc_On = 'STG' THEN 'T'
                  WHEN emp_ded.Calc_On = 'STH' THEN 'T'
                  WHEN emp_ded.Calc_On = 'H' THEN 'T'
                  WHEN emp_ded.Calc_On = 'F' THEN 'T'
                  ELSE NULL
                END                                                 AS BASIS_TYPE,
                CASE
                  WHEN emp_ded.Calc_On = 'D' THEN 'D'
                  ELSE 'A'
                END                                                 AS UNIT_TYPE,
                CASE
                  WHEN emp_ded.Calc_On = 'D' THEN 100
                  WHEN emp_ded.Calc_By = 'P' THEN emp_ded.Calc_Rate
                  ELSE 0
                END                                                 AS 'PERCENT',
                CASE
                  WHEN emp_ded.Calc_On = 'D' THEN 100
                  WHEN emp_ded.Calc_By = 'F' THEN emp_ded.Calc_Rate
                  ELSE 0
                END                                                 AS FLAT_AMOUNT,
                Upper(Format(emp_ded.Created_On, 'MM/dd/yyyy'))     AS DATE_ADDED,
                0                                                   AS REMAINING_BAL,-- need to check
                'Y'                                                 AS DEDUCT_FROM_BAL,-- need to check
                'A'                                                 AS LMT_LIMIT_ON,
                Cast(emp_ded.Cap_Lifetime_Amt AS NUMERIC(10, 2))    AS LMT_AMOUNT,
                eo.Pay_Frequency                                    AS LMT_FREQUENCY,
                'W'                                                 AS LMT_USE_DAY,
                0                                                   AS LMT_1ST_DAY,
                0                                                   AS DEAL_MEMO_NUMBER,
                CASE
                  WHEN emp_ded.Priority > 99 THEN 99
                  ELSE emp_ded.Priority
                END                                                 AS PRIORITY,
                NULL                                                AS LOAN_NUMBER,
                0                                                   AS ORIG_BALANCE,
                0                                                   AS EARNINGS_LIMIT,
                NULL                                                AS VENDOR_ID,
                0                                                   AS EARNINGS_MINIMUM,
                NULL                                                AS EXPIRE_DATE,
                Upper(Format(emp_ded.Effective_Date, 'MM/dd/yyyy')) AS ACTIVATION_DATE,
                NULL                                                AS UNION_ID,
                NULL                                                AS GEO_BASIS,
                NULL                                                AS SPECIAL_OPTIONS,
                'caps'                                              AS ENTRY_LOGIN_NAME,
                Upper(Format(emp_ded.Created_On, 'MM/dd/yyyy'))     AS DATE_ENTERED,
                Upper(Format(emp_ded.Created_On, 'hh:mm'))          AS TIME_ENTERED,
                0                                                   AS IN_USE
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master emaster
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee eo ON eo.Eor_Employee_Master_Id = emaster.Eor_Employee_Master_Id
                                                AND eo.Is_Deleted = 0
                                                AND emaster.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp_ded.Eor_Employee_Id = eo.Eor_Employee_Id
                                                               AND emp_ded.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Deduction_Type pdt ON pdt.Deduction_Type_Id = emp_ded.Deduction_Type_Id
                                                   AND pdt.Is_Deleted = 0
       INNER JOIN dbo.employee emp ON Replace(emp.SSN, '-', '') = emaster.SSN
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = emp_ded.Client_Id
                                         AND cl.Is_Deleted = 0
ORDER  BY SSN;

UPDATE dbo.permded
SET    PAY_CODE = 'OVPYDED'
WHERE  PAY_CODE IN ( 'RECCS', 'REC', 'RECST' )

UPDATE dbo.permded
SET    PAY_CODE = 'IRACAPS'
WHERE  PAY_CODE = 'IRA';

UPDATE dbo.permded
SET    PAY_CODE = 'ADV'
WHERE  PAY_CODE = 'ADV1';

UPDATE dbo.permded
SET    PAY_CODE = 'WIR'
WHERE  PAY_CODE = 'WIRE';