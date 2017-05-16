--employee
DELETE FROM Dbo.Employee;

GO

IF Object_id('tempdb..#zz_employee') IS NOT NULL
  DROP TABLE #zz_employee;

IF Object_id('tempdb..#zz_employee2') IS NOT NULL
  DROP TABLE #zz_employee2;

SELECT DISTINCT CASE
                  WHEN Len(emast.ssn) > 8 THEN Stuff(( Stuff(Iif(( Isnull(emast.is_ssn_verified, 0) = 0
                                                                   AND Substring(emast.ssn, 1, 1) = 9 ), 'P' + Substring(emast.ssn, 2, Len(emast.ssn)), emast.ssn), 4, 0, '-') ), 7, 0, '-')
                  ELSE Iif(( Isnull(emast.is_ssn_verified, 0) = 0
                             AND Substring(emast.ssn, 1, 1) = 9 ), 'P' + Substring(emast.ssn, 2, Len(emast.ssn)), emast.ssn)
                END                                                                                                                                                                AS SSN,
                Upper(Concat(Replace(Replace(emast.last_name, ',', ''), '.', ''), ', ', Replace(Replace(emast.first_name, ',', ''), '.', '')))                                                                         AS NAME,
                Upper(padd.addr_line_1)                                                                                                                                            AS ADDRESS_LINE_1,
                Upper(Iif(padd.addr_line_2 = '`', NULL, padd.addr_line_2))                                                                                                         AS ADDRESS_LINE_2,
                ''                                                                                                                                                                 AS ADDRESS_LINE_3,
                ''                                                                                                                                                                 AS ADDRESS_LINE_4,
                Upper(padd.city)                                                                                                                                                   AS city,
                Upper(padd.state)                                                                                                                                                  AS state,
                padd.zip,
                ''                                                                                                                                                                 AS RESIDENT_COUNTY,
                ''                                                                                                                                                                 AS TAX_COUNTY,
                Upper(padd.country)                                                                                                                                                AS COUNTRY_CODE,
                ''                                                                                                                                                                 AS FOREIGN_PROVINCE,
                Iif(emast.phone1 IS NOT NULL
                    AND emast.phone1 != '', Concat('(', LEFT(emast.phone1, 3), ')', ' ', Substring(emast.phone1, 3, 3), '-', Substring(emast.phone1, 7, Len(emast.phone1))), NULL) AS PHONE_NUMBER,
                Iif(emast.phone2 IS NOT NULL
                    AND emast.phone2 != '', Concat('(', LEFT(emast.phone2, 3), ')', ' ', Substring(emast.phone2, 3, 3), '-', Substring(emast.phone2, 7, Len(emast.phone2))), NULL) AS MOBILE_PHONE,
                ''                                                                                                                                                                 AS COMMENTS,-- Still needs to check whether to get all comments
                0                                                                                                                                                                  AS OVER_PAYMENT,-- still needs to get from recoup
                ''                                                                                                                                                                 AS OVERPAY_HISTORY,
                Upper(Format(emast.birth_date, 'MM/dd/yyyy'))                                                                                                                       AS BIRTH_DATE,
                Upper(padd.country)                                                                                                                                                AS HOME_COUNTRY,
                Upper(padd.state)                                                                                                                                                  AS HOME_STATE,
                NULL                                                                                                                                                               AS HOME_CITY,
                CASE
                  WHEN padd.city = 'PA' THEN 'PSD'
                  ELSE NULL
                END                                                                                                                                                                AS HOME_SUB_DIV_TYP,
                NULL                                                                                                                                                               AS HOME_SUB_DIV_COD,
                'N'                                                                                                                                                                AS LOCK_OUT,-- Need to check 
                CASE
                  WHEN fed.filing_status = 1
                        OR fed.filing_status = 3 THEN 'S'
                  WHEN fed.filing_status = 2 THEN 'M'
                  WHEN fed.filing_status = 4 THEN 'A'
                  ELSE 'S'
                END                                                                                                                                                                AS MARITAL_STATUS,
                Upper(ISNULL(emast.gender, 'N'))                                                                                                                                                AS SEX,
                CASE
                  WHEN emast.ethnicity = 'W' THEN 'WH'
                  WHEN emast.ethnicity = 'I' THEN 'AN'
                  WHEN emast.ethnicity = 'A' THEN 'AS'
                  WHEN emast.ethnicity = 'B' THEN 'AA'
                  WHEN emast.ethnicity = 'H' THEN 'H'
                  WHEN emast.ethnicity = 'P' THEN 'AP'
                  ELSE 'NG'
                END                                                                                                                                                                AS ETHNIC_CODE,
                0                                                                                                                                                                  AS LAST_DEALMEMO,
                0                                                                                                                                                                  AS LAST_ADDRESS,
                NULL                                                                                                                                                               AS DIRECT_DEPOSIT,
                NULL                                                                                                                                                               AS DD_DELIVERY_METH,
                CASE
                  WHEN eoi9.created_on IS NOT NULL THEN Upper(Format(eoi9.created_on, 'MM/dd/yyyy'))
                  ELSE NULL
                END                                                                                                                                                                AS DATE_I9_RECEIVED,
                CASE
                  WHEN eoi9.a_expiry_date != NULL THEN Upper(Format(eoi9.a_expiry_date, 'MM/dd/yyyy'))
                  WHEN eoi9.b_expiry_date != NULL THEN Upper(Format(eoi9.b_expiry_date, 'MM/dd/yyyy'))
                  WHEN eoi9.c_expiry_date != NULL THEN Upper(Format(eoi9.c_expiry_date, 'MM/dd/yyyy'))
                  ELSE NULL
                END                                                                                                                                                                AS I9_END_DATE,
                NULL                                                                                                                                                               AS INDEMNIFICATION,
                NULL                                                                                                                                                               AS LOCK_EXEMPTIONS,-- check how to populate data
                CASE
                  WHEN eoc.fed_id IS NOT NULL THEN Concat(Substring(eoc.fed_id, 0, 3), '-', Substring(eoc.fed_id, 3, Len(eoc.fed_id)))
                  ELSE NULL
                END                                                                                                                                                                AS TAX_ID_NUMBER,
                NULL                                                                                                                                                               AS AGENT_NUMBER,-- need to map it separately
                CASE
                  WHEN madd.eor_employee_id IS NOT NULL THEN 1
                  ELSE NULL
                END                                                                                                                                                                AS ADDRESS_NUMBER,
                NULL                                                                                                                                                               AS LAST_NAME_CHANGE,--all null values in C&C  DB
                0                                                                                                                                                                  AS BAL_FWD_OVERPAY,-- need to check on recoup
                0                                                                                                                                                                  AS INTERNAL_OVERPAY,
                0                                                                                                                                                                  AS BAL_FWD_IOVER,
                Upper(Replace(Replace(emast.last_name, ',', ''), '.', ''))                                                                                                         AS last_name,
                Upper(Replace(Replace(emast.first_name, ',', ''), '.', ''))                                                                                                        AS first_name,
                Upper(Replace(Replace(emast.middle_initial, ',', ''), '.', ''))                                                                                                    AS middle_initial,
                NULL                                                                                                                                                               AS TITLE,
                NULL                                                                                                                                                               AS W2_NAME,
                NULL                                                                                                                                                               AS W2_ADDRESS_1,
                NULL                                                                                                                                                               AS W2_ADDRESS_2,
                NULL                                                                                                                                                               AS W2_ADDRESS_3,
                NULL                                                                                                                                                               AS W2_ADDRESS_4,
                NULL                                                                                                                                                               AS W2_CITY,
                NULL                                                                                                                                                               AS W2_COUNTY_CODE,
                NULL                                                                                                                                                               AS W2_STATE,
                NULL                                                                                                                                                               AS W2_ZIP_CODE,
                NULL                                                                                                                                                               AS W2_COUNTRY,
                'N'                                                                                                                                                                I9_STATUS,-- caps does not store any data related to this
                CASE
                  WHEN eo.eor_id = 3
                        OR fed.is_sui_res_state = 1 THEN 'Y'
                  ELSE 'N'
                END                                                                                                                                                                AS TAX_AS_RESIDENT,
                NULL                                                                                                                                                               GST_NUMBER,
                NULL                                                                                                                                                               DATE_GST_ENTERED,
                NULL                                                                                                                                                               DEDUCT_GST,
                NULL                                                                                                                                                               GST_YEAR_END,
                NULL                                                                                                                                                               LAST_ADDR_CHANGE,/*perminent/mailing address?*/
                CASE
                  WHEN emp_type.employee_type LIKE 'NRA%'
                        OR ( emast.citizen_status != 'G'
                             AND emast.citizen_status != 'C' ) THEN 'N'
                  ELSE 'R'
                END                                                                                                                                                                RESIDENT_STATUS,
                NULL                                                                                                                                                               DECEASED,
                NULL                                                                                                                                                               QST_NUMBER,
                NULL                                                                                                                                                               HR_REMARK,-- need to check
                NULL                                                                                                                                                               ADDRESS_STYLE_ID,
                NULL                                                                                                                                                               AS DIR_DEP_NUMBER,
                NULL                                                                                                                                                               AS HST_NUMBER,
                CASE
                  WHEN ps.max_pay_date != NULL THEN Upper(Format(ps.max_pay_date, 'MM/dd/yyyy'))
                  ELSE NULL
                END                                                                                                                                                                AS LAST_PAYMENT,
                NULL                                                                                                                                                               AS LAST_COMMGPAY,
                lga.amount                                                                                                                                                         AS LAST_GARNISH,
                Upper(Iif(emast.middle_initial = ',', '', emast.middle_initial))                                                                                                   AS MIDDLE_NAME,
                NULL                                                                                                                                                               AS OTH_TAX_ID,--to be discussed
                NULL                                                                                                                                                               AS EMPLOYEE_ID_NUM,--to be discussed 
                NULL                                                                                                                                                               AS EMPLOYEE_ID_TYPE,
                NULL                                                                                                                                                               AS FAKE_EIN,
                NULL                                                                                                                                                               AS VALID_EIN_STATUS,
                NULL                                                                                                                                                               AS MM_LETTER_SENT,
                NULL                                                                                                                                                               AS MM_LETTER_NUMBER,
                NULL                                                                                                                                                               AS DIRDEP_SCHEDULE,
                NULL                                                                                                                                                               AS NAME_SUFFIX,
                NULL                                                                                                                                                               AS VERIFIED_DATE,/*caps pay doesn't have this info*/
                NULL                                                                                                                                                               AS VERIFIED_BY,/*caps pay doesn't have this info*/
                emast.email                                                                                                                                                        AS EMAIL_ADDRESS,
                CASE
                  WHEN Len(emast.ssn) > 8 THEN Stuff(( Stuff(Iif(( Isnull(emast.is_ssn_verified, 0) = 0
                                                                   AND Substring(emast.ssn, 1, 1) = 9 ), 'P' + Substring(emast.ssn, 2, Len(emast.ssn)), emast.ssn), 4, 0, '-') ), 7, 0, '-')
                  ELSE Iif(( Isnull(emast.is_ssn_verified, 0) = 0
                             AND Substring(emast.ssn, 1, 1) = 9 ), 'P' + Substring(emast.ssn, 2, Len(emast.ssn)), emast.ssn)
                END                                                                                                                                                                AS ORIGINAL_SSN,
                NULL                                                                                                                                                               AS SSN_CHANGE_DATE,/*caps pay doesn't have track of it*/
                NULL                                                                                                                                                               AS ATTRIBUTE,--all null values in C&C  DB
                NULL                                                                                                                                                               AS SEPARATED_VET,--to be discussed
                NULL                                                                                                                                                               AS DISCHARGE_DATE,--all null values in C&C  DB
                Replace(i9.a_document_num, ' ', '')                                                                                                                                AS PASSPORT_NUMBER,
                CASE
                  WHEN i9.a_expiry_date != NULL THEN Upper(Format(i9.a_expiry_date, 'MM/dd/yyyy'))
                  ELSE NULL
                END                                                                                                                                                                AS PASSPORT_EXPIRY,
                NULL                                                                                                                                                               AS NATIONALITY,--all null values in C&C  DB
                NULL                                                                                                                                                               AS COUNTRY_OF_RES,--all null values in C&C  DB
                NULL                                                                                                                                                               AS EXPAT_STATUS,--all null values in C&C  DB
                NULL                                                                                                                                                               AS EEA_CITIZEN,--to be discussed 
                NULL                                                                                                                                                               AS PARTNER_SSN,--all null values in C&C  DB
                NULL                                                                                                                                                               AS PARTNER_LAST,--all null values in C&C  DB
                NULL                                                                                                                                                               AS PARTNER_FIRST,--all null values in C&C  DB
                NULL                                                                                                                                                               AS PARTNER_INITIAL,--all null values in C&C  DB
                NULL                                                                                                                                                               AS PARTNER_MIDDLE,---all null values in C&C  DB
                NULL                                                                                                                                                               AS SPECIAL_OPTIONS,--to be discussed 
                'caps'                                                                                                                                                             AS ENTRY_LOGIN_NAME,
                Upper(Format(emast.created_on, 'MM/dd/yyyy'))                                                                                                                       AS DATE_ENTERED,
                Upper(Format(emast.created_on, 'hh:mm'))                                                                                                                           AS TIME_ENTERED,
                0                                                                                                                                                                  AS IN_USE /*need to be discussed*/
INTO   #zz_employee
FROM   Capspay.Eo_Eor_Employee_Master emast WITH (Nolock)
       INNER JOIN Capspay.Eo_Eor_Employee eo WITH (Nolock) ON eo.eor_employee_master_id = emast.eor_employee_master_id
       INNER JOIN Capspay.Eo_Eor_Employee_Address padd WITH (Nolock) ON padd.eor_employee_id = eo.eor_employee_id
                                                                        AND padd.addr_type = 'P'
                                                                        AND padd.is_latest = 1
                                                                        AND padd.effective_date = (SELECT TOP (1) t1.effective_date
                                                                                                   FROM   Capspay.Eo_Eor_Employee_Address t1
                                                                                                   WHERE  t1.is_deleted = 0
                                                                                                          AND t1.addr_type = 'P'
                                                                                                          AND t1.eor_employee_id = eo.eor_employee_id
                                                                                                          AND t1.is_latest = 1
                                                                                                   ORDER  BY t1.effective_date DESC)
       LEFT JOIN Capspay.Eo_Eor_Employee_Address madd WITH (Nolock) ON madd.eor_employee_id = eo.eor_employee_id
                                                                       AND madd.is_mailing_active = 1
                                                                       AND madd.is_latest = 1
                                                                       AND madd.is_deleted = 0
                                                                       AND madd.addr_type = 'M'
                                                                       AND madd.effective_date = (SELECT TOP (1) t1.effective_date
                                                                                                  FROM   Capspay.Eo_Eor_Employee_Address t1
                                                                                                  WHERE  t1.is_deleted = 0
                                                                                                         AND t1.addr_type = 'M'
                                                                                                         AND t1.eor_employee_id = eo.eor_employee_id
                                                                                                         AND t1.is_mailing_active = 1
                                                                                                  ORDER  BY t1.effective_date DESC)
       INNER JOIN Dbo.Emp_Ssn t1 WITH (Nolock) ON t1.ssn = emast.ssn
	  --INNER JOIN ( SELECT DISTINCT sheet.Ssn FROM CapsPay.Ps_Pay_Sheet sheet INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
	  --WHERE ig.Is_Deleted = 0 AND sheet.Is_Deleted = 0 AND ig.Client_Id = 9040) dssn ON dssn.Ssn = emast.SSN
       LEFT JOIN Capspay.Eo_Eor_Employee_W4_Fed fed WITH (Nolock) ON fed.eor_employee_id = eo.eor_employee_id
                                                                     AND fed.is_deleted = 0
                                                                     AND fed.is_latest = 1
       LEFT JOIN Capspay.Eo_Eor_Employee_I9 eoi9 WITH (Nolock) ON eoi9.eor_employee_id = eo.eor_employee_id
                                                                  AND eoi9.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp eoc WITH (Nolock) ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                                   AND eoc.is_deleted = 0
       LEFT JOIN Capspay.Aa_Employee_Type emp_type WITH (Nolock) ON emp_type.employee_type_id = eo.employee_type_id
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
                  GROUP  BY ps.eor_employee_id) lga ON lga.eor_employee_id = eo.eor_employee_id
       LEFT JOIN Capspay.Eo_Eor_Employee_I9 i9 ON i9.eor_employee_id = eo.eor_employee_id
                                                  AND i9.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Employee_I9_Document_Check_List i9c ON i9c.document_id = I9.a_document
                                                                       AND I9C.is_deleted = 0
                                                                       AND I9C.document_description LIKE '%passport%'
WHERE  emast.is_deleted = 0
       AND eo.is_deleted = 0
       AND padd.is_deleted = 0
       AND padd.is_latest = 1
       AND padd.addr_type = 'P'
       -- AND emast.SSN = '522591556'
       AND eo.eor_id = 3
       AND Len(Concat(Replace(Replace(emast.last_name, ',', ''), '.', ''), ', ', emast.first_name)) <= 30
       AND Len(padd.city) <= 20
       AND Len(padd.addr_line_1) <= 30
       AND Len(COALESCE(padd.addr_line_2, '')) <= 30
       AND Len(COALESCE(i9.a_document_num, '')) <= 9
       AND Len(COALESCE(emast.email, '')) <= 60
       AND Len(COALESCE(emast.middle_initial, '')) < 2;

GO

SELECT *,
       Dense_rank()
         OVER(
           Partition BY ssn
           ORDER BY NAME, address_line_1, address_line_2, address_line_3, address_line_4, city, state, zip, resident_county, tax_county, country_code, foreign_province, phone_number, mobile_phone, comments, over_payment, overpay_history, birth_date, home_country, home_state, home_city, home_sub_div_typ, home_sub_div_cod, lock_out, marital_status, sex, ethnic_code, last_dealmemo, last_address, direct_deposit, dd_delivery_meth, date_i9_received, i9_end_date, indemnification, lock_exemptions, tax_id_number, agent_number, address_number, last_name_change, bal_fwd_overpay, internal_overpay, bal_fwd_iover, last_name, first_name, middle_initial, title, w2_name, w2_address_1, w2_address_2, w2_address_3, w2_address_4, w2_city, w2_county_code, w2_state, w2_zip_code, w2_country, i9_status, tax_as_resident, gst_number, date_gst_entered, deduct_gst, gst_year_end, last_addr_change, resident_status, deceased, qst_number, hr_remark, address_style_id, dir_dep_number, hst_number, last_payment,
         last_commgpay,
         last_garnish, middle_name, oth_tax_id, employee_id_num, employee_id_type, fake_ein, valid_ein_status, mm_letter_sent, mm_letter_number, dirdep_schedule, name_suffix, verified_date, verified_by, email_address, original_ssn, ssn_change_date, attribute, separated_vet, discharge_date, passport_number, passport_expiry, nationality, country_of_res, expat_status, eea_citizen, partner_ssn, partner_last, partner_first, partner_initial, partner_middle, special_options, entry_login_name, date_entered, time_entered, in_use) AS dr
INTO   #zz_employee2
FROM   #zz_employee;

GO

DELETE FROM #zz_employee2
WHERE  dr > 1

GO

ALTER TABLE #zz_employee2
  DROP COLUMN dr

GO

UPDATE #zz_employee2
SET SEX = 'N'
WHERE COALESCE(SEX, '') = '';

INSERT INTO Dbo.Employee
            (ssn,
             NAME,
             address_line_1,
             address_line_2,
             address_line_3,
             address_line_4,
             city,
             state,
             zip_code,
             resident_county,
             tax_county,
             country_code,
             foreign_province,
             phone_number,
             mobile_phone,
             comments,
             over_payment,
             overpay_history,
             birth_date,
             home_country,
             home_state,
             home_city,
             home_sub_div_typ,
             home_sub_div_cod,
             lock_out,
             marital_status,
             sex,
             ethnic_code,
             last_dealmemo,
             last_address,
             direct_deposit,
             dd_delivery_meth,
             date_i9_received,
             i9_end_date,
             indemnification,
             lock_exemptions,
             tax_id_number,
             agent_number,
             address_number,
             last_name_change,
             bal_fwd_overpay,
             internal_overpay,
             bal_fwd_iover,
             last_name,
             first_name,
             middle_initial,
             title,
             w2_name,
             w2_address_1,
             w2_address_2,
             w2_address_3,
             w2_address_4,
             w2_city,
             w2_county_code,
             w2_state,
             w2_zip_code,
             w2_country,
             i9_status,
             tax_as_resident,
             gst_number,
             date_gst_entered,
             deduct_gst,
             gst_year_end,
             last_addr_change,
             resident_status,
             deceased,
             qst_number,
             hr_remark,
             address_style_id,
             dir_dep_number,
             hst_number,
             last_payment,
             last_commgpay,
             last_garnish,
             middle_name,
             oth_tax_id,
             employee_id_num,
             employee_id_type,
             fake_ein,
             valid_ein_status,
             mm_letter_sent,
             mm_letter_number,
             dirdep_schedule,
             name_suffix,
             verified_date,
             verified_by,
             email_address,
             original_ssn,
             ssn_change_date,
             attribute,
             separated_vet,
             discharge_date,
             passport_number,
             passport_expiry,
             nationality,
             country_of_res,
             expat_status,
             eea_citizen,
             partner_ssn,
             partner_last,
             partner_first,
             partner_initial,
             partner_middle,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT *
FROM   #zz_employee2;

GO 
