DELETE FROM dbo.w4

IF Object_id('tempdb..#zz_w4') IS NOT NULL
  DROP TABLE #zz_w4;

IF Object_id('tempdb..#zz_w4_final') IS NOT NULL
  DROP TABLE #zz_w4_final;

SELECT DISTINCT emp.SSN                                       AS SSN,
                CASE
                  WHEN eo.Eor_Id = 3 THEN 'PAI'
                  ELSE 'CAPS'
                END                                           AS PAYROLL_COMPANY,
                NULL                                          PRODUCTION_COMP,-- in caps we dont store i9 for each client. it is at employee level
                CASE
                  WHEN fed.filing_status = 1 OR fed.filing_status = 4
                        OR fed.filing_status = 3 THEN 'S'
                  WHEN fed.filing_status = 2 THEN 'M'                 
                  ELSE NULL
                END                                           AS MARITAL_STATUS,
                CASE WHEN fed.filing_status = 4 THEN 1 ELSE fed.Num_Allowances END AS NUMB_OF_EXEMPTS,
                'Y'                                           AS W4_ON_FILE,
                Upper(Format(eo.Eor_Hire_Date, 'MM/dd/yyyy')) AS HIRE_DATE,
                NULL                                          AS TERMINATION_DATE,
                NULL                                          AS CT_WITHHOLD_CODE,
                NULL                                          AS SPECIAL_OPTIONS,
                'caps'                                        AS ENTRY_LOGIN_NAME,
                Upper(Format(fed.Created_On, 'MM/dd/yyyy'))   AS DATE_ENTERED,
                Upper(Format(fed.Created_On, 'hh:mm'))        AS TIME_ENTERED,
                0                                             AS in_use
INTO   #zz_w4
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master emast
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee eo ON eo.Eor_Employee_Master_Id = emast.Eor_Employee_Master_Id
       INNER JOIN dbo.employee emp ON Replace(emp.SSN, '-', '') = emast.SSN
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_W4_Fed fed ON fed.Eor_Employee_Id = eo.Eor_Employee_Id
                                                       AND fed.Is_Deleted = 0
                                                       AND fed.Is_Latest = 1
WHERE  emast.Is_Deleted = 0
       AND eo.Is_Deleted = 0
       AND eo.Eor_Id = 3
       -- AND emp.ssn = '042-64-4037'
ORDER  BY SSN;

--SELECT * FROM #zz_w4
--WHERE SSN = '042-64-4037';
SELECT *,
       Dense_rank()
         OVER(
           Partition BY ssn, PAYROLL_COMPANY
           ORDER BY date_entered, time_entered) AS rowid
INTO   #zz_w4_final
FROM   #zz_w4;

DELETE #zz_w4_final
WHERE  rowid > 1;

--DELETE dbo.w4
--WHERE ssn = '102-50-8372' AND hire_date = '12/15/2013';

--DELETE #zz_w4_final
--WHERE ssn = '674-50-1276' AND MARITAL_STATUS = 'A'


INSERT INTO dbo.w4
            (SSN,
             PAYROLL_COMPANY,
             PRODUCTION_COMP,
             MARITAL_STATUS,
             NUMB_OF_EXEMPTS,
             W4_ON_FILE,
             HIRE_DATE,
             TERMINATION_DATE,
             CT_WITHHOLD_CODE,
             SPECIAL_OPTIONS,
             ENTRY_LOGIN_NAME,
             DATE_ENTERED,
             TIME_ENTERED,
             IN_USE)
SELECT DISTINCT SSN,
       PAYROLL_COMPANY,
       PRODUCTION_COMP,
       MARITAL_STATUS,
       NUMB_OF_EXEMPTS,
       W4_ON_FILE,
       HIRE_DATE,
       TERMINATION_DATE,
       CT_WITHHOLD_CODE,
       SPECIAL_OPTIONS,
       ENTRY_LOGIN_NAME,
       DATE_ENTERED,
       TIME_ENTERED,
       IN_USE
FROM   #zz_w4_final 


SELECT *
FROM   dbo.w4
WHERE  ssn IN (SELECT ssn
               FROM   dbo.w4
               GROUP  BY ssn
               HAVING Count(1) > 1) 

;

DELETE FROM dbo.w4
WHERE ssn = '102-50-8372' AND hire_date = '12/15/2013';

--DELETE FROM dbo.w4
--WHERE ssn = '674-50-1276' AND hire_date = '04/27/2013'