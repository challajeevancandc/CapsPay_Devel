IF OBJECT_ID('tempdb..#tmp_checks') IS NOT NULL
  DROP TABLE #tmp_checks;

SELECT TOP 1 NULL								 AS CHECK_SEQUENCE,			   /*no relevant column found in Capspay, No clue what it is- is this an Auto generated Number ?*/
             NULL								 AS CL_EMPLOYER_ID,			   /*no relevant column found in Capspay, No clue what this field is ?*/
             'PAI'								 AS PAYROLL_COMPANY,		   /*Tempororily hardcoded for Music tours*/
             NULL								 AS BANK_CODE,				   /*Required Column- No default value provided. Need information.*/
             ps.Check_Number						 AS CHECK_NUMBER,			   
             ps.Ssn								 AS SSN,					   
             NULL								 AS TAX_ID_NUMBER,			   /*Need to UnderStand - how to retrieve this*/
             ps.Payee							 AS NAME,					   
             NULL								 AS GROSS,				   
             ps.Net_Amount						 AS NET,					   
             invg.Pay_Date						 AS CHECK_DATE,			   
             NULL								 AS DATE_OF_PRINTING,		   /*Required Column- There is no column relevant to this in Capspay. Need information.*/
             invg.Pay_Date						 AS PROCESSING_DATE,		   
             invg.Pay_Date						 AS PAY_DATE,				   
             NULL								 AS EFFECTIVE_DATE,			   /*Required Column- There is no column relevant to this in Capspay. Need information.*/
             YEAR(invg.Pay_Date)					 AS PAY_YEAR,				   
             DATEPART(wk, invg.Pay_Date)			 AS PAY_WEEK,				   
             MONTH(invg.Pay_Date)					 AS PAY_MONTH,				   
             NULL								 AS CHECK_STATUS,			   /*Required Column- There is no column relevant to this in Capspay. Need information. No default value provided*/
             NULL								 AS STATUS_DATE,			   /*Need to UnderStand - What Column is this*/
             NULL								 AS VALID,				   /*Need to UnderStand - What Column is this*/
             NULL								 AS P45_SEQUENCE,			   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS PAYROLL_ID,			   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS UK_TAX_CODE,			   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS WEEK_1_MONTH_1,			   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS UK_PAY_FREQUENCY,		   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS NI_LETTER,				   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS LATE_REASON,			   /*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL								 AS MARITAL_STATUS,			   /**/
             NULL								 AS EXEMPTIONS,			   /**/
             NULL								 AS COMBINE_ON_CHECK,		   /*Required Column- There is no column relevant to this in Capspay. Need information. No default value provided*/
             NULL								 AS REVERSES_SEQ,			   /**/
             NULL								 AS REVERSED_BY_SEQ,		   /**/
             NULL								 AS CLEAR_DATE,			   /**/
             NULL								 AS CLEAR_STATUS,			   /**/
             NULL								 AS LAST_YEARS_CHECK,		   /**/
             NULL								 AS CHECK_RUN,				   /**/
             NULL								 AS EMPR_OF_RECORD,			   /**/
             NULL								 AS CASHABLE,				   /**/
             NULL								 AS AP_CHECK_NUM,			   /**/
             NULL								 AS RETURNED,				   /**/
             NULL								 AS PRINTED_ADDRESS,		   /**/
             NULL								 AS REMARKS,				   /**/
             NULL								 AS PRINT_TIME,			   /**/
             NULL								 AS NUM_CONT_FORMS,			   /**/
             NULL								 AS DIRECT_DEPOSIT,			   /**/
             NULL								 AS BLANK_CHECK,			   /**/
             NULL								 AS ON_SITE_CHECK,			   /**/
             NULL								 AS ORIG_CK_STATUS,			   /**/
             NULL								 AS DIRECT_DEP_TYPE,		   /**/
             NULL								 AS TAX_COUNTY,			   /**/
             NULL								 AS WORK_COUNTRY,			   /**/
             NULL								 AS WORK_STATE,			   /**/
             NULL								 AS WORK_COUNTY,			   /**/
             NULL								 AS WORK_CITY,				   /**/
             NULL								 AS RESIDENT_COUNTRY,		   /**/
             NULL								 AS RESIDENT_STATE,			   /**/
             NULL								 AS RESIDENT_COUNTY,		   /**/
             NULL								 AS RESIDENT_CITY,			   /**/
             NULL								 AS RESIDENT_ADDR_1,		   /**/
             NULL								 AS RESIDENT_ADDR_2,		   /**/
             NULL								 AS RESIDENT_ADDR_3,		   /**/
             NULL								 AS RESIDENT_ADDR_4,		   /**/
             NULL								 AS RESIDENT_CITY_NM,		   /**/
             NULL								 AS RESIDENT_ZIP,			   /**/
             NULL								 AS DD_TRANSMIT_DATE,		   /**/
             NULL								 AS STATE_EXEMPTS,			   /**/
             NULL								 AS STATE_MAR_STATUS,		   /**/
             NULL								 AS WAIVER_EXEMPTS,			   /**/
             NULL								 AS WAIVR_MAR_STATUS,		   /**/
             NULL								 AS CT_WITHHOLD_CODE,		   /**/
             NULL								 AS SPECIAL_OPTIONS,		   /**/
             'caps'								 AS ENTRY_LOGIN_NAME,		   
             UPPER(FORMAT(pp.Created_On, 'dd-MMM-yy'))	 AS DATE_ENTERED,			   
             UPPER(FORMAT(pp.Created_On, 'hh:mm'))	 AS TIME_ENTERED,			   
             NULL AS IN_USE												   /**/
		   INTO #tmp_checks
FROM   CapsPay.Ps_Payment pp 
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id AND ps.Is_Deleted = 0
JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id AND invg.Is_Deleted = 0
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
WHERE ps.Check_Number = 800092839

--SELECT TOP 10 Check_Number,* FROM CapsPay.Ps_Payment WHERE Check_Number > 0 AND Is_Deleted = 0
--ORDER BY 1 DESC

SELECT * FROM #tmp_checks
UPDATE #tmp_checks
SET    gross = a.gross
FROM   #tmp_checks tmp
       JOIN (SELECT SUM(tch.total_gross) AS gross,
                    ps.check_number
             FROM   CapsPay.Tc_Timecard_Header tch
             JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                               AND ps.is_deleted = 0
             WHERE  tch.is_deleted = 0
             GROUP  BY
              ps.check_number) a ON tmp.check_number = a.check_number 


		    SELECT 