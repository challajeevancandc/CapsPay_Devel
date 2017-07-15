DELETE FROM dbo.emptax;

IF Object_id('tempdb..#zz_symmetry_defualts') IS NOT NULL
  DROP TABLE #zz_symmetry_defualts

SELECT DISTINCT stateabbrev,
                description,
                internalparmname,
                defaultvalue
INTO   #zz_symmetry_defualts
FROM   SymmetryTaxes.dbo.state_parms
ORDER  BY stateabbrev;

IF Object_id('tempdb..#zz_employee_state_w4') IS NOT NULL
  DROP TABLE #zz_employee_state_w4

SELECT eos.*
INTO   #zz_employee_state_w4
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_W4_State eos
       INNER JOIN SymmetryTaxes.dbo.#zz_symmetry_defualts t1 ON eos.State = t1.stateabbrev
                                                                AND eos.Internal_Param_Name = t1.internalparmname
WHERE  eos.Is_Deleted = 0
       AND Year(eos.Created_On) > 2014
       AND t1.defaultvalue != eos.Value
       AND eos.Effective_Date = (SELECT TOP(1) t2.Effective_Date
                                 FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_W4_State t2
                                 WHERE  t2.Is_Deleted = 0
                                        AND t2.Eor_Employee_Id = eos.Eor_Employee_Id
                                        AND t2.State = eos.State
                                 ORDER  BY t2.Effective_Date DESC)
ORDER  BY eos.State,
          eos.Eor_Employee_Id;

IF Object_id('tempdb..#zz_employee_state_w4_final') IS NOT NULL
  DROP TABLE #zz_employee_state_w4_final

SELECT DISTINCT Eor_Employee_Id,
                State
INTO   #zz_employee_state_w4_final
FROM   #zz_employee_state_w4;

IF Object_id('tempdb..#zz_emp_tax') IS NOT NULL
  DROP TABLE #zz_emp_tax

SELECT DISTINCT eo.Eor_Employee_Id,
                emp.SSN                                    AS ssn,
                CAST(t1.State AS NVARCHAR(3))                                   AS pay_code,
                CASE
                  WHEN eo.Eor_Id = 1 THEN 'CAPS'
                  ELSE 'PAI'
                END                                        AS payroll_company,
                NULL                                       AS production_comp,
                NULL                                       AS project_number,
                NULL                                       AS deal_memo_number,
                NULL                                       AS rcvd_state_form,
                0                                          AS added_amount,
                0                                          AS added_percent,
                0                                          AS exemptions,
                0                                          AS override_amount,
                0                                          AS override_percent,
                0                                          AS exemption_amount,
                'N'                                        AS override_exempt,
                ''                                         AS remarks,
                CASE
                  WHEN fed.filing_status = 1
                        OR fed.filing_status = 3 THEN 'S'
                  WHEN fed.filing_status = 2 THEN 'M'
                  WHEN fed.filing_status = 4 THEN 'A'
                  ELSE NULL
                END                                        AS override_status,
                NULL                                       AS spouse_works,
                NULL                                       AS basis_type,
                NULL                                       AS amount_frequency,
                NULL                                       AS corp_or_indiv,
                NULL                                       AS remaining_bal,
                NULL                                       AS deduct_from_bal,
                NULL                                       AS lmt_limit_on,
                NULL                                       AS lmt_amount,
                NULL                                       AS lmt_frequency,
                NULL                                       AS lmt_use_day,
                NULL                                       AS lmt_1st_day,
                NULL                                       AS start_eff_date,
                NULL                                       AS end_eff_date,
                NULL                                       AS special_options,
                'caps'                                     AS entry_login_name,
                Upper(Format(fed.Created_On, 'MM/dd/yyyy')) AS DATE_ENTERED,
                Upper(Format(fed.Created_On, 'hh:mm'))     AS TIME_ENTERED,
                NULL                                       AS in_use
INTO   #zz_emp_tax
FROM   #zz_employee_state_w4_final t1
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = t1.Eor_Employee_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master em ON em.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
       INNER JOIN dbo.employee emp ON Replace(emp.SSN, '-', '') = em.SSN
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_W4_Fed fed ON fed.Eor_Employee_Id = eo.Eor_Employee_Id
                                                        AND fed.Is_Deleted = 0
                                                        AND fed.Is_Latest = 1
WHERE  eo.Is_Deleted = 0
       AND em.Is_Deleted = 0
	  AND eo.Eor_Id = 3
ORDER BY ssn	  ;

UPDATE #zz_employee_state_w4
SET Value = 0
WHERE Value IN (' ', '')
;

UPDATE #zz_employee_state_w4
SET    Value = 0
WHERE  ( Internal_Param_Name = 'ADDITIONALVETERAN'
          OR Internal_Param_Name = 'ADDITIONALWH-NYC'
          OR Internal_Param_Name = 'ADDITIONALWH-YONKERS'
          OR Internal_Param_Name = 'ADDITIONALWITHHOLDING'
          OR Internal_Param_Name = 'SUPPLEMENTAL' )
       AND Value IN ( 'Texas', 'California', 'CA', 'CA - California', '', ' ' );

IF Object_id('tempdb..#zz_emp_tax_exemptions') IS NOT NULL
  DROP TABLE #zz_emp_tax_exemptions

SELECT t1.Eor_Employee_Id,
       t1.pay_code,
       t1.ssn,
	  SUM(CONVERT(NUMERIC, ISNULL(t2.Value, 0))) AS res_exemptions
INTO   #zz_emp_tax_exemptions
FROM   #zz_emp_tax t1
       INNER JOIN #zz_employee_state_w4 t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                              AND t2.State = t1.pay_code
WHERE  t2.State != 'PR'
       AND ( t2.Internal_Param_Name = 'ADDITIONALALLOWANCES'
              OR t2.Internal_Param_Name = 'AGEANDBLINDNESSEXEMPTIONS'
              OR t2.Internal_Param_Name = 'ALLOWANCEBASEDONDEDUCTIONSOPTIONAL'
              OR t2.Internal_Param_Name = 'ALLOWANCEBASEDONSPECIALDEDUCTION'
              OR t2.Internal_Param_Name = 'BASICALLOWANCES'
              OR t2.Internal_Param_Name = 'DEPENDENTALLOWANCES'
              OR t2.Internal_Param_Name = 'DEPENDENTEXEMPTIONS'
              OR t2.Internal_Param_Name = 'PERSONALALLOWANCES'
              OR t2.Internal_Param_Name = 'PERSONALEXEMPTION'
              OR t2.Internal_Param_Name = 'PERSONALEXEMPTIONS'
              OR t2.Internal_Param_Name = 'REGULARALLOWANCES'
              OR t2.Internal_Param_Name = 'TOTALALLOWANCES'
              OR t2.Internal_Param_Name = 'TOTALALLOWANCESNYC' )
GROUP  BY t1.Eor_Employee_Id,
          t1.ssn,
          t1.pay_code;

UPDATE #zz_emp_tax
SET    exemptions = t2.res_exemptions
FROM   #zz_emp_tax t1
       INNER JOIN #zz_emp_tax_exemptions t2 ON t2.Eor_Employee_Id = t1.Eor_Employee_Id
                                               AND t2.pay_code = t1.pay_code

IF Object_id('tempdb..#zz_emp_tax_added_amount') IS NOT NULL
  DROP TABLE #zz_emp_tax_added_amount
  
SELECT t1.Eor_Employee_Id,
       t1.pay_code,
       t1.ssn,
	  Sum(CONVERT(DECIMAL(8,2), ISNULL(t2.Value, 0.0))) AS res_added_amount
INTO   #zz_emp_tax_added_amount
FROM   #zz_emp_tax t1
       INNER JOIN #zz_employee_state_w4 t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                              AND t2.State = t1.pay_code
WHERE  t2.State != 'PR'
       AND ( t2.Internal_Param_Name = 'ADDITIONALVETERAN'
              OR t2.Internal_Param_Name = 'ADDITIONALWH-NYC'
              OR t2.Internal_Param_Name = 'ADDITIONALWH-YONKERS'
              OR t2.Internal_Param_Name = 'ADDITIONALWITHHOLDING'
              OR t2.Internal_Param_Name = 'SUPPLEMENTAL' )

GROUP  BY t1.Eor_Employee_Id,
          t1.ssn,
          t1.pay_code;

UPDATE #zz_emp_tax
SET    added_amount = t2.res_added_amount
FROM   #zz_emp_tax t1
       INNER JOIN #zz_emp_tax_added_amount t2 ON t2.Eor_Employee_Id = t1.Eor_Employee_Id
                                                 AND t2.pay_code = t1.pay_code

IF Object_id('tempdb..#zz_emp_tax_added_percent') IS NOT NULL
  DROP TABLE #zz_emp_tax_added_percent

SELECT t1.Eor_Employee_Id,
       t1.pay_code,
       t1.ssn,
       CONVERT(DECIMAL, Sum(CONVERT(DECIMAL, Isnull(t2.Value, 0.00)))) AS res_added_percent
INTO   #zz_emp_tax_added_percent
FROM   #zz_emp_tax t1
       INNER JOIN #zz_employee_state_w4 t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                              AND t2.State = t1.pay_code
WHERE  t2.State != 'PR'
       AND ( t2.Internal_Param_Name = 'ADDITIONALWHPERCENTAGE'
              OR t2.Internal_Param_Name = 'COUNTYPERCENT' )
GROUP  BY t1.Eor_Employee_Id,
          t1.ssn,
          t1.pay_code;

UPDATE #zz_emp_tax
SET    added_percent = t2.res_added_percent
FROM   #zz_emp_tax t1
       INNER JOIN #zz_emp_tax_added_percent t2 ON t2.Eor_Employee_Id = t1.Eor_Employee_Id
                                                  AND t2.pay_code = t1.pay_code

IF Object_id('tempdb..#zz_emp_tax_override_amount') IS NOT NULL
  DROP TABLE #zz_emp_tax_override_amount

--SELECT t1.Eor_Employee_Id,
--       t1.pay_code,
--       t1.ssn ,-- 	  t2.Value
--        SUM(CONVERT(DECIMAL, COALESCE(t2.Value, 0.0))) AS res_override_amount
-- -- INTO   #zz_emp_tax_override_amount
--FROM   #zz_emp_tax t1
--       INNER JOIN #zz_employee_state_w4 t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
--                                              AND t2.State = t1.pay_code
--WHERE  t2.State != 'PR'
--       AND ( t2.Internal_Param_Name = 'REDUCEDWITHHOLDING'
--              OR t2.Internal_Param_Name = 'TOTALEXEMPTIONAMT' )
--GROUP  BY t1.Eor_Employee_Id,
--          t1.ssn,
--          t1.pay_code;
--UPDATE #zz_emp_tax
--SET    override_amount = t2.res_override_amount
--FROM   #zz_emp_tax t1
--       INNER JOIN #zz_emp_tax_override_amount t2 ON t2.Eor_Employee_Id = t1.Eor_Employee_Id
--                                                    AND t2.pay_code = t1.pay_code
IF Object_id('tempdb..#zz_emp_tax_override_percent') IS NOT NULL
  DROP TABLE #zz_emp_tax_override_percent

SELECT t1.Eor_Employee_Id,
       t1.pay_code,
       t1.ssn,
       CONVERT(DECIMAL, Sum(CONVERT(DECIMAL, Isnull(t2.Value, 0.00)))) AS res_override_percent
INTO   #zz_emp_tax_override_percent
FROM   #zz_emp_tax t1
       INNER JOIN #zz_employee_state_w4 t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                              AND t2.State = t1.pay_code
WHERE  t2.State != 'PR'
       AND ( t2.Internal_Param_Name = 'NONRESPERCENTAGE'
              OR t2.Internal_Param_Name = 'PERCENTFEDERAL'
              OR t2.Internal_Param_Name = 'PERCENTSTATE' )
GROUP  BY t1.Eor_Employee_Id,
          t1.ssn,
          t1.pay_code;

UPDATE #zz_emp_tax
SET    override_percent = t2.res_override_percent
FROM   #zz_emp_tax t1
       INNER JOIN #zz_emp_tax_override_percent t2 ON t2.Eor_Employee_Id = t1.Eor_Employee_Id
                                                     AND t2.pay_code = t1.pay_code

IF Object_id('tempdb..#zz_emp_tax_override_status') IS NOT NULL
  DROP TABLE #zz_emp_tax_override_status

SELECT t1.Eor_Employee_Id,
       t1.pay_code,
       t1.ssn,
       CASE
         WHEN t2.Value = '0'
               OR t2.Value = ''
               OR t2.Value = 'MS' THEN 'S'
         WHEN t2.Value = 'MH' THEN 'H'
         WHEN t2.Value = 'MJ' THEN 'M'
         ELSE t1.override_status
       END AS res_override_status
INTO   #zz_emp_tax_override_status
FROM   #zz_emp_tax t1
       INNER JOIN #zz_employee_state_w4 t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                              AND t2.State = t1.pay_code
WHERE  ( t2.Internal_Param_Name = 'FILINGSTATUS'
          OR t2.Internal_Param_Name = 'HEADOFHOUSEHOLD' )
       AND t1.override_status != t2.Value;

UPDATE #zz_emp_tax
SET    override_status = t2.res_override_status
FROM   #zz_emp_tax t1
       INNER JOIN #zz_emp_tax_override_status t2 ON t2.Eor_Employee_Id = t1.Eor_Employee_Id
                                                    AND t2.pay_code = t1.pay_code;


UPDATE #zz_emp_tax
SET exemptions = 999
WHERE exemptions > 999;

UPDATE #zz_emp_tax
SET pay_code = 'NYC'
WHERE pay_code = 'NY';

INSERT INTO dbo.emptax
            (SSN,
             PAY_CODE,
             PAYROLL_COMPANY,
             PRODUCTION_COMP,
             PROJECT_NUMBER,
             DEAL_MEMO_NUMBER,
             RCVD_STATE_FORM,
             ADDED_AMOUNT,
             ADDED_PERCENT,
             EXEMPTIONS,
             OVERRIDE_AMOUNT,
             OVERRIDE_PERCENT,
             EXEMPTION_AMOUNT,
             OVERRIDE_EXEMPT,
             REMARKS,
             OVERRIDE_STATUS,
             SPOUSE_WORKS,
             BASIS_TYPE,
             AMOUNT_FREQUENCY,
             CORP_OR_INDIV,
             REMAINING_BAL,
             DEDUCT_FROM_BAL,
             LMT_LIMIT_ON,
             LMT_AMOUNT,
             LMT_FREQUENCY,
             LMT_USE_DAY,
             LMT_1ST_DAY,
             START_EFF_DATE,
             END_EFF_DATE,
             SPECIAL_OPTIONS,
             ENTRY_LOGIN_NAME,
             DATE_ENTERED,
             TIME_ENTERED,
             IN_USE)
SELECT SSN,
       CONCAT(PAY_CODE, 'SWT'),
       PAYROLL_COMPANY,
       PRODUCTION_COMP,
       PROJECT_NUMBER,
       DEAL_MEMO_NUMBER,
       RCVD_STATE_FORM,
       ADDED_AMOUNT,
       ADDED_PERCENT,
       EXEMPTIONS,
       OVERRIDE_AMOUNT,
       OVERRIDE_PERCENT,
       EXEMPTION_AMOUNT,
       OVERRIDE_EXEMPT,
       REMARKS,
       OVERRIDE_STATUS,
       SPOUSE_WORKS,
       BASIS_TYPE,
       AMOUNT_FREQUENCY,
       CORP_OR_INDIV,
       REMAINING_BAL,
       DEDUCT_FROM_BAL,
       LMT_LIMIT_ON,
       LMT_AMOUNT,
       LMT_FREQUENCY,
       LMT_USE_DAY,
       LMT_1ST_DAY,
       START_EFF_DATE,
       END_EFF_DATE,
       SPECIAL_OPTIONS,
       ENTRY_LOGIN_NAME,
       DATE_ENTERED,
       TIME_ENTERED,
       0 AS IN_USE
FROM   #zz_emp_tax; 


