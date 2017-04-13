--employee
DELETE FROM dbo.employee;

INSERT INTO dbo.employee
            (SSN,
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
             FOREIGN_PROVINCE,
             PHONE_NUMBER,
             MOBILE_PHONE,
             COMMENTS,
             OVER_PAYMENT,
             OVERPAY_HISTORY,
             BIRTH_DATE,
             HOME_COUNTRY,
             HOME_STATE,
             HOME_CITY,
             HOME_SUB_DIV_TYP,
             HOME_SUB_DIV_COD,
             LOCK_OUT,
             MARITAL_STATUS,
             SEX,
             ETHNIC_CODE,
             LAST_DEALMEMO,
             LAST_ADDRESS,
             DIRECT_DEPOSIT,
             DD_DELIVERY_METH,
             DATE_I9_RECEIVED,
             I9_END_DATE,
             INDEMNIFICATION,
             LOCK_EXEMPTIONS,
             TAX_ID_NUMBER,
             AGENT_NUMBER,
             ADDRESS_NUMBER,
             LAST_NAME_CHANGE,
             BAL_FWD_OVERPAY,
             INTERNAL_OVERPAY,
             BAL_FWD_IOVER,
             LAST_NAME,
             FIRST_NAME,
             MIDDLE_INITIAL,
             TITLE,
             W2_NAME,
             W2_ADDRESS_1,
             W2_ADDRESS_2,
             W2_ADDRESS_3,
             W2_ADDRESS_4,
             W2_CITY,
             W2_COUNTY_CODE,
             W2_STATE,
             W2_ZIP_CODE,
             W2_COUNTRY,
             I9_STATUS,
             TAX_AS_RESIDENT,
             GST_NUMBER,
             DATE_GST_ENTERED,
             DEDUCT_GST,
             GST_YEAR_END,
             LAST_ADDR_CHANGE,
             RESIDENT_STATUS,
             DECEASED,
             QST_NUMBER,
             HR_REMARK,
             ADDRESS_STYLE_ID,
             DIR_DEP_NUMBER,
             HST_NUMBER,
             LAST_PAYMENT,
             LAST_COMMGPAY,
             LAST_GARNISH,
             MIDDLE_NAME,
             OTH_TAX_ID,
             EMPLOYEE_ID_NUM,
             EMPLOYEE_ID_TYPE,
             FAKE_EIN,
             VALID_EIN_STATUS,
             MM_LETTER_SENT,
             MM_LETTER_NUMBER,
             DIRDEP_SCHEDULE,
             NAME_SUFFIX,
             VERIFIED_DATE,
             VERIFIED_BY,
             EMAIL_ADDRESS,
             ORIGINAL_SSN,
             SSN_CHANGE_DATE,
             ATTRIBUTE,
             SEPARATED_VET,
             DISCHARGE_DATE,
             PASSPORT_NUMBER,
             PASSPORT_EXPIRY,
             NATIONALITY,
             COUNTRY_OF_RES,
             EXPAT_STATUS,
             EEA_CITIZEN,
             PARTNER_SSN,
             PARTNER_LAST,
             PARTNER_FIRST,
             PARTNER_INITIAL,
             PARTNER_MIDDLE,
             SPECIAL_OPTIONS,
             ENTRY_LOGIN_NAME,
             DATE_ENTERED,
             TIME_ENTERED,
             IN_USE)
SELECT DISTINCT CASE
                  WHEN Len(emast.ssn) > 8 THEN Stuff(( Stuff(emast.ssn, 4, 0, '-') ), 7, 0, '-')
                  ELSE emast.ssn
                END                                             AS SSN,
                Concat(emast.last_name, ', ', emast.first_name) AS NAME,
                padd.addr_line_1                                AS ADDRESS_LINE_1,
                padd.addr_line_2                                AS ADDRESS_LINE_2,
                ''                                              AS ADDRESS_LINE_3,
                ''                                              AS ADDRESS_LINE_4,
                padd.city,
                padd.state,
                padd.zip,
                ''                                              AS RESIDENT_COUNTY,
                ''                                              AS TAX_COUNTY,
                padd.country                                    AS COUNTRY_CODE,
                ''                                              AS FOREIGN_PROVINCE,
                emast.phone1                                    AS PHONE_NUMBER,
                emast.phone2                                    AS MOBILE_PHONE,
                ''                                              AS COMMENTS,-- Still needs to check whether to get all comments 
                0                                               AS OVER_PAYMENT,-- still needs to get from recoup
                ''                                              AS OVERPAY_HISTORY,
                Upper(Format(emast.birth_date, 'dd-MMM-yy'))    AS BIRTH_DATE,
                padd.country                                    AS HOME_COUNTRY,
                padd.state                                      AS HOME_STATE,
                NULL                                            AS HOME_CITY,
                CASE
                  WHEN padd.city = 'PA' THEN 'PSD'
                  ELSE NULL
                END                                             AS HOME_SUB_DIV_TYP,
                NULL                                            AS HOME_SUB_DIV_COD,
                'N'                                             AS LOCK_OUT,-- Need to check 
                CASE
                  WHEN fed.filing_status = 1
                        OR fed.filing_status = 3 THEN 'S'
                  WHEN fed.filing_status = 2 THEN 'M'
                  WHEN fed.filing_status = 4 THEN 'A'
                  ELSE 'S'
                END                                             AS MARITAL_STATUS,
                emast.gender                                    AS SEX,
                CASE
                  WHEN emast.ethnicity = 'W' THEN 'WH'
                  WHEN emast.ethnicity = 'I' THEN 'AN'
                  WHEN emast.ethnicity = 'A' THEN 'AS'
                  WHEN emast.ethnicity = 'B' THEN 'AA'
                  WHEN emast.ethnicity = 'H' THEN 'H'
                  WHEN emast.ethnicity = 'P' THEN 'AP'
                  ELSE 'NG'
                END                                             AS ETHNIC_CODE,
                0                                               AS LAST_DEALMEMO,
                0                                               AS LAST_ADDRESS,
                NULL                                            AS DIRECT_DEPOSIT,
                NULL                                            AS DD_DELIVERY_METH,
                CASE
                  WHEN eoi9.created_on IS NOT NULL THEN Upper(Format(eoi9.created_on, 'dd-MMM-yy'))
                  ELSE NULL
                END                                             AS DATE_I9_RECEIVED,
                CASE
                  WHEN eoi9.a_expiry_date != NULL THEN Upper(Format(eoi9.a_expiry_date, 'dd-MMM-yy'))
                  WHEN eoi9.b_expiry_date != NULL THEN Upper(Format(eoi9.b_expiry_date, 'dd-MMM-yy'))
                  WHEN eoi9.c_expiry_date != NULL THEN Upper(Format(eoi9.c_expiry_date, 'dd-MMM-yy'))
                  ELSE NULL
                END                                             AS I9_END_DATE,
                NULL                                            AS INDEMNIFICATION,
                NULL                                            AS LOCK_EXEMPTIONS,-- check how to populate data
                CASE
                  WHEN eoc.fed_id IS NOT NULL THEN Concat(Substring(eoc.Fed_Id, 0, 3), '-', Substring(eoc.Fed_Id, 3, Len(eoc.Fed_Id)))
                  ELSE NULL
                END                                             AS TAX_ID_NUMBER,
                NULL                                            AS AGENT_NUMBER,-- need to map it separately
                CASE
                  WHEN madd.Eor_Employee_Id IS NOT NULL THEN 1
                  ELSE NULL
                END                                             AS ADDRESS_NUMBER,
                NULL                                            AS LAST_NAME_CHANGE,--all null values in C&C  DB
                0                                               AS BAL_FWD_OVERPAY,-- need to check on recoup
                0                                               AS INTERNAL_OVERPAY,
                0                                               AS BAL_FWD_IOVER,
                emast.last_name,
                emast.first_name,
                emast.middle_initial,
                NULL                                            AS TITLE,
                NULL                                            AS W2_NAME,
                NULL                                            AS W2_ADDRESS_1,
                NULL                                            AS W2_ADDRESS_2,
                NULL                                            AS W2_ADDRESS_3,
                NULL                                            AS W2_ADDRESS_4,
                NULL                                            AS W2_CITY,
                NULL                                            AS W2_COUNTY_CODE,
                NULL                                            AS W2_STATE,
                NULL                                            AS W2_ZIP_CODE,
                NULL                                            AS W2_COUNTRY,
                'N'                                             I9_STATUS,-- caps does not store any data related to this
                CASE
                  WHEN eo.Eor_Id = 3
                        OR fed.Is_Sui_Res_State = 1 THEN 'Y'
                  ELSE 'N'
                END                                             AS TAX_AS_RESIDENT,
                NULL                                            GST_NUMBER,
                NULL                                            DATE_GST_ENTERED,
                NULL                                            DEDUCT_GST,
                NULL                                            GST_YEAR_END,
                NULL                                            LAST_ADDR_CHANGE,/*perminent/mailing address?*/
                CASE
                  WHEN emp_type.employee_type LIKE 'NRA%'
                        OR ( emast.Citizen_Status != 'G'
                             AND emast.Citizen_Status != 'C' ) THEN 'N'
                  ELSE 'R'
                END                                             RESIDENT_STATUS,
                NULL                                            DECEASED,
                NULL                                            QST_NUMBER,
                NULL                                            HR_REMARK,-- need to check
                NULL                                            ADDRESS_STYLE_ID,
                NULL                                            AS DIR_DEP_NUMBER,
                NULL                                            AS HST_NUMBER,
                CASE
                  WHEN ps.max_pay_date != NULL THEN Upper(Format(ps.max_pay_date, 'dd-MMM-yy'))
                  ELSE NULL
                END                                             AS LAST_PAYMENT,
                NULL                                            AS LAST_COMMGPAY,
                lga.amount                                      AS LAST_GARNISH,
                emast.middle_initial                            AS MIDDLE_NAME,
                NULL                                            AS OTH_TAX_ID,--to be discussed
                NULL                                            AS EMPLOYEE_ID_NUM,--to be discussed 
                NULL                                            AS EMPLOYEE_ID_TYPE,
                NULL                                            AS FAKE_EIN,
                NULL                                            AS VALID_EIN_STATUS,
                NULL                                            AS MM_LETTER_SENT,
                NULL                                            AS MM_LETTER_NUMBER,
                NULL                                            AS DIRDEP_SCHEDULE,
                NULL                                            AS NAME_SUFFIX,
                NULL                                            AS VERIFIED_DATE,/*caps pay doesn't have this info*/
                NULL                                            AS VERIFIED_BY,/*caps pay doesn't have this info*/
                emast.email                                     AS EMAIL_ADDRESS,
                emast.ssn                                       AS ORIGINAL_SSN,
                NULL                                            AS SSN_CHANGE_DATE,/*caps pay doesn't have track of it*/
                NULL                                            AS ATTRIBUTE,--all null values in C&C  DB
                NULL                                            AS SEPARATED_VET,--to be discussed
                NULL                                            AS DISCHARGE_DATE,--all null values in C&C  DB
                i9.a_document_num                               AS PASSPORT_NUMBER,
                CASE
                  WHEN i9.a_expiry_date != NULL THEN Upper(Format(i9.a_expiry_date, 'dd-MMM-yy'))
                  ELSE NULL
                END                                             AS PASSPORT_EXPIRY,
                NULL                                            AS NATIONALITY,--all null values in C&C  DB
                NULL                                            AS COUNTRY_OF_RES,--all null values in C&C  DB
                NULL                                            AS EXPAT_STATUS,--all null values in C&C  DB
                NULL                                            AS EEA_CITIZEN,--to be discussed 
                NULL                                            AS PARTNER_SSN,--all null values in C&C  DB
                NULL                                            AS PARTNER_LAST,--all null values in C&C  DB
                NULL                                            AS PARTNER_FIRST,--all null values in C&C  DB
                NULL                                            AS PARTNER_INITIAL,--all null values in C&C  DB
                NULL                                            AS PARTNER_MIDDLE,---all null values in C&C  DB
                NULL                                            AS SPECIAL_OPTIONS,--to be discussed 
                'caps'                                          AS ENTRY_LOGIN_NAME,
                Upper(Format(emast.Created_On, 'dd-MMM-yy'))    AS DATE_ENTERED,
                Upper(Format(emast.Created_On, 'hh:mm'))        AS TIME_ENTERED,
                0                                               AS IN_USE /*need to be discussed*/
-- INTO #zz_employee_temp
FROM   Capspay.Eo_Eor_Employee_Master emast WITH (NOLOCK)
       INNER JOIN Capspay.Eo_Eor_Employee eo WITH (NOLOCK) ON eo.eor_employee_master_id = emast.eor_employee_master_id
       INNER JOIN Capspay.Eo_Eor_Employee_Address padd WITH (NOLOCK) ON padd.eor_employee_id = eo.eor_employee_id
											   AND padd.Addr_Type = 'P' AND padd.Is_Latest = 1 
                                                          AND padd.Effective_Date = (SELECT TOP (1) t1.Effective_Date
                                                                                     FROM   CapsPay.Eo_Eor_Employee_Address t1
                                                                                     WHERE  t1.Is_Deleted = 0
                                                                                            AND t1.Addr_Type = 'P'
                                                                                            AND t1.Eor_Employee_Id = eo.Eor_Employee_Id
                                                                                            AND t1.Is_Latest = 1
                                                                                     ORDER  BY t1.Effective_Date DESC)
       LEFT JOIN CapsPay.Eo_Eor_Employee_Address madd WITH (NOLOCK) ON madd.Eor_Employee_Id = eo.Eor_Employee_Id
                                                         AND madd.Is_Mailing_Active = 1
                                                         AND madd.Is_Latest = 1
                                                         AND madd.Is_Deleted = 0
											  AND madd.Addr_Type = 'M'
                                                         AND madd.Effective_Date = (SELECT TOP (1) t1.Effective_Date
                                                                                    FROM   CapsPay.Eo_Eor_Employee_Address t1
                                                                                    WHERE  t1.Is_Deleted = 0
                                                                                           AND t1.Addr_Type = 'M'
                                                                                           AND t1.Eor_Employee_Id = eo.Eor_Employee_Id
                                                                                           AND t1.Is_Mailing_Active = 1
                                                                                    ORDER  BY t1.Effective_Date DESC)
       INNER JOIN dbo.emp_ssn t1 WITH (NOLOCK) ON t1.ssn = emast.SSN
       LEFT JOIN Capspay.Eo_Eor_Employee_W4_Fed fed WITH (NOLOCK) ON fed.eor_employee_id = eo.eor_employee_id
                                                       AND fed.is_deleted = 0
                                                       AND fed.is_latest = 1
       LEFT JOIN Capspay.Eo_Eor_Employee_I9 eoi9 WITH (NOLOCK) ON eoi9.eor_employee_id = eo.eor_employee_id
                                                    AND eoi9.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp eoc WITH (NOLOCK) ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                     AND eoc.is_deleted = 0
       LEFT JOIN Capspay.Aa_Employee_Type emp_type WITH (NOLOCK) ON emp_type.employee_type_id = eo.employee_type_id
                                                      AND emp_type.is_deleted = 0
       LEFT JOIN (SELECT eor_employee_id,
                         Max(pay_date) AS max_pay_date
                  FROM   Capspay.Ps_Pay_Sheet
                  WHERE  is_deleted = 0
                  GROUP  BY eor_employee_id) ps ON ps.eor_employee_id = eo.eor_employee_id
       LEFT JOIN (SELECT ps.eor_employee_id,
                         Max(pd.amount) AS amount
                  FROM   Capspay.Ps_Pay_Sheet ps
                         JOIN Capspay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                         AND pd.is_deleted = 0
                                                         AND pd.eor_employee_garnishment_id IS NOT NULL
                         LEFT JOIN (SELECT ps.eor_employee_id,
                                           Max(ps.pay_date) AS latest_garn_date
                                    FROM   Capspay.Ps_Pay_Sheet ps
                                           JOIN Capspay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                                           AND pd.is_deleted = 0
                                                                           AND pd.eor_employee_garnishment_id IS NOT NULL
                                    WHERE  ps.is_deleted = 0
                                    GROUP  BY eor_employee_id) AS garn_max_date ON garn_max_date.eor_employee_id = ps.eor_employee_id
                                                                                   AND garn_max_date.latest_garn_date = pd.deduction_date
                  WHERE  ps.is_deleted = 0
                  GROUP  BY ps.Eor_Employee_Id) lga ON lga.eor_employee_id = eo.eor_employee_id
       LEFT JOIN CapsPay.Eo_Eor_Employee_I9 i9 ON i9.Eor_Employee_Id = eo.Eor_Employee_Id
                                                  AND i9.Is_Deleted = 0
       LEFT JOIN CapsPay.Eo_Eor_Employee_I9_Document_Check_List i9c ON i9c.Document_Id = I9.A_Document
                                                                       AND I9C.Is_Deleted = 0
                                                                       AND I9C.Document_Description LIKE '%passport%'
WHERE  emast.is_deleted = 0
       AND eo.is_deleted = 0
       AND padd.is_deleted = 0
       AND padd.is_latest = 1
       AND padd.addr_type = 'P'
       -- AND emast.SSN = '522591556'
       AND eo.eor_id = 3
       AND Len(Concat(emast.last_name, ', ', emast.first_name)) < 30
       AND Len(padd.city) < 20
       AND Len(padd.Addr_Line_1) < 30
       AND Len(COALESCE(padd.Addr_Line_2, '')) < 30
       AND Len(COALESCE(i9.A_Document_Num, '')) < 9
       AND Len(COALESCE(emast.Email, '')) < 60
       AND Len(COALESCE(emast.Middle_Initial, '')) < 2
	  -- AND emast.SSN = '114742309'

--AND emast.ssn IN ( '602108915', '468114047', '486869931', '573290448',
--                   '551356433', '602109935', '610448339', '350480791',
--                   '530658832', '215068565', '147842316', '141788471',
--                   '062607692', '058668168', '057622054', '049760540',
--                   '047524405', '218804176', '212725391', '150561130',
--                   '247376119', '468216130', '608513304', '350801343',
--                   '433210627', '397443169', '117941088', '222684056',
--                   '593387277', '135907742', '215068565', '185642216',
--                   '238415195', '543062182', '572554468', '321823750',
--                   '564883054', '573656975', '597567286', '439065288',
--                   '024649870', '020623191', '146666882', '143881942',
--                   '615073733', '616261894', '026462970', '060860624',
--                   '135684437', '137585640', '278613804', '124576342',
--                   '260961669', '105489587', '023587372', '990000041',
--                   '990000044', '990000043', '990000037', '279906024',
--                   '013642673', '020524667', '020642144', '030482378',
--                   '041720388', '047524405', '047763499', '051429247',
--                   '060701212', '558577679', '548271456', '238415195',
--                   '543062182', '602108915', '459026544', '593345139',
--                   '570770572', '621621477', '568450331', '267953594',
--                   '433210627', '228512057', '219173657', '365150871',
--                   '059741028', '350801343', '140643563', '345481850',
--                   '547693127', '149020901', '468114047', '486869931',
--                   '564278473', '602108915', '163601261', '046883406',
--                   '287647339', '256557472', '617775767', '488841493',
--                   '123564405', '140826346', '177703224', '203426132',
--                   '213270597', '412068980', '530723039', '547456197',
--                   '547936313', '552111658', '573656975', '321823750',
--                   '558650808', '618039668', '533080366', '154669815',
--                   '546476353', '127501008', '123809895', '856818010',
--                   '047808576', '102508372', '106609881', '108542733',
--                   '127625782', '131804870', '151442653', '152560900',
--                   '171583018', '173441613', '001724426', '001629626',
--                   '002643773', '002740165', '005740448', '005822249',
--                   '006258925', '006883470', '007768014', '007888061' ); 
DELETE FROM
 dbo.employee
WHERE  SSN IN ('114-74-2309', '273-60-3707','278-61-3804','334-58-2020','545-17-9009','613-23-8125','618-58-3035','652-20-5295')

SELECT ssn
FROM   dbo.employee
GROUP BY ssn
HAVING COUNT(1) > 1;

--SELECT -- eo.Eor_Employee_Id
--eod.*
--FROM   CapsPay.Eo_Eor_Employee_Address eod
--       INNER JOIN CapsPay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = eod.Eor_Employee_Id
--       INNER JOIN CapsPay.Eo_Eor_Employee_Master em ON em.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
--WHERE  eod.Is_Deleted = 0
--       AND eo.Is_Deleted = 0
--       AND em.Is_Deleted = 0
--	  AND eod.Is_Latest = 1
--      -- AND eod.Addr_Type = 'M'
--       --AND eod.Is_Mailing_Active = 1
--	  AND SSN = '114742309'
--GROUP  BY eo.Eor_Employee_Id,
--          eod.Addr_Type
--HAVING Count(eod.Eor_Employee_Address_Id) > 1 
