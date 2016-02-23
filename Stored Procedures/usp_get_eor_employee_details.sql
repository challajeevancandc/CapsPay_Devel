DROP PROCEDURE Capspay.[usp_get_eor_employee_details]

Go

CREATE PROCEDURE Capspay.[usp_get_eor_employee_details] (@P_Eor_Id          TINYINT,
                                                         @P_Eor_Employee_Id INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT    DISTINCT      Emp.eor_employee_id AS eorEmployeeId,
                      Emp.eor_id AS eorId,
                      Emp_m.eor_employee_master_id AS eorEmployeeMasterId,
                      Emp_m.ssn AS ssn,
                      Emp.[status] AS employeeStatus,
                      Emp.term_date AS termDate,
                      Emp_m.last_name AS lastName,
                      Emp_m.first_name AS firstName,
                      Emp_m.middle_initial AS middleInitial,
                      Emp_m.gender AS gender,
                      Emp_m.citizen_status AS citizenStatus,
                      Emp_type.employee_type_id AS employeeTypeId,
                      Emp_type.employee_type AS employeeType,
                      Emp_type.is_allow_fed_w4_override AS isAllowFedW4Override,
                      Emp_m.nra_expiry_date AS nraExpiryDate,
                      Emp_m.birth_date AS birthDate,
                      Emp.eor_hire_date AS eorHireDate,
                      Emp_m.ethnicity AS ethnicity,
                      Emp_m.email AS email,
                      Emp_m.phone1 AS phone1,
                      Emp_m.phone2 AS phone2,
                      Emp.is_pay_to_agent AS isPayToAgent,
                      Agent.agent_id AS agentId,
                      Agent.agent_name AS agentName,
                      Agent.agent_num AS agentNum,
                      Emp.warning_message AS warningMessage,
                      Emp.pay_frequency AS payFrequency,
                      Emp.is_expense_on_sep_check AS isExpenseOnSepCheck,
                      Emp.check_memo AS checkMemo,
                      Emp_m.home_venue AS homeVenue,
                      Emp_m.home_division AS homeDivision,
                      Emp_m.home_department AS homeDepartment,
                      --Eor_cl_rehire.client_id AS clientId,
                      --Cl.client_name AS clientName,
                      --Eor_cl_rehire.client_hire_date AS clientHireDate,
                      --Eor_cl_rehire.rehire_date AS rehireDate,
                      Emp_m.is_deleted AS deleted,
                      Emp.is_deleted AS employeeDeleted,
                      Emp_m.update_count AS updateCount,
                      Emp.update_count AS employeeUpdateCount,
                      Usr.updated_by AS updateUser,
                      Usr.[user_id] AS userId,
                      Emp_m.updated_on AS updateDatetime,
                      emp_m.is_ssn_verified AS isSsnVerified,
                      --Address Fields
                      Emp_perm_addr.eor_employee_address_id AS pEorEmployeeAddressId,
                      Emp_perm_addr.addr_type AS pAddressType,
                      Emp_perm_addr.effective_date AS pEffectiveDate,
                      Emp_perm_addr.addr_line_1 AS pAddressLine1,
                      Emp_perm_addr.addr_line_2 AS pAddressLine2,
                      Emp_perm_addr.city AS pCity,
                      Emp_perm_addr.[state] AS pState,
                      Emp_perm_addr.country AS pCountry,
                      Emp_perm_addr.zip AS pZip,
                      Emp_perm_addr.addr_geocode AS pAddressGeocode,
                      Emp_perm_addr.municipality_code AS pMunicipalityCode,
                      Emp_perm_addr.school_district_code AS pSchoolDistrictCode,
                      Emp_perm_addr.transit_district_code AS pTransitDistrictCode,
                      Emp_perm_addr.is_mailing_active AS pIsMailingActive,
                      Emp_perm_addr.is_deleted AS pDeleted,
                      Emp_perm_addr.update_count AS pUpdateCount,
                      Perm_addr_usr.[user_id] AS pUserId,
                      Emp_perm_addr.updated_on AS pUpdateDatetime,
                      --Mailing Fields
                      Emp_mailing_addr.eor_employee_address_id AS mailingEorEmployeeAddressId,
                      Emp_mailing_addr.addr_type AS mailingAddressType,
                      Emp_mailing_addr.effective_date AS mailingEffectiveDate,
                      Emp_mailing_addr.addr_line_1 AS mailingAddressLine1,
                      Emp_mailing_addr.addr_line_2 AS mailingAddressLine1,
                      Emp_mailing_addr.city AS mailingCity,
                      Emp_mailing_addr.[state] AS mailingState,
                      Emp_mailing_addr.country AS mailingCountry,
                      Emp_mailing_addr.zip AS mailingZip,
                      Emp_mailing_addr.addr_geocode AS mailingAddressGeocode,
                      Emp_mailing_addr.municipality_code AS mailingMunicipalityCode,
                      Emp_mailing_addr.school_district_code AS mailingSchoolDistrictCode,
                      Emp_mailing_addr.transit_district_code AS mailingTransitDistrictCode,
                      Emp_mailing_addr.is_mailing_active AS mailingIsMailingActive,
                      Emp_mailing_addr.is_deleted AS mailingDeleted,
                      Emp_mailing_addr.update_count AS mailingUpdateCount,
                      Mailing_addr_usr.[user_id] AS mailingUserId,
                      Emp_mailing_addr.updated_on AS mailingUpdateDatetime,
                      --W4 Fed Fields
                      Emp_w4_fed.eor_employee_w4_fed_id AS eorEmployeeW4FederalId,
                      Emp_w4_fed.filing_status AS w4FederalFilingStatus,
                      Emp_w4_fed.num_allowances AS w4FederalNumAllowances,
                      Emp_w4_fed.additional_wh AS w4FederalAdditionalWh,
                      Emp_w4_fed.is_fwt_exempt AS w4FederalIsFwtExempt,
                      Emp_w4_fed.exempt_expiry AS w4FederalExemptExpiry,
                      Emp_w4_fed.is_sui_res_state AS w4FederalIsSuiResState,
                      Emp_w4_fed.is_specify_sui_state AS w4FederalIsSpecifySuiState,
                      Emp_w4_fed.sui_state AS w4FederalSuiState,
                      Emp_w4_fed.effective_date AS w4FederalEffectiveDate,
                      Emp_w4_fed.is_irs_status_lock AS w4FederalIsIrsStatusLock,
                      Emp_w4_fed.is_deleted AS w4FederalDeleted,
                      Emp_w4_fed.update_count AS w4FederalUpdateCount,
                      Emp_w4_fed_usr.[user_id] AS w4FederalUserId,
                      Emp_w4_fed.updated_on AS w4FederalUpdateDatetime
      FROM            Capspay.Eo_Eor_Employee_Master Emp_m
      INNER JOIN      Capspay.Eo_Eor_Employee Emp ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
                                                     AND Emp.is_deleted = 0
      INNER JOIN      Capspay.Aa_Employee_Type Emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
                                                           AND Emp_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Client_Rehire Eor_cl_rehire ON Eor_cl_rehire.eor_employee_id = Emp.eor_employee_id
                                                                             AND Eor_cl_rehire.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Client Cl ON Cl.client_id = Eor_cl_rehire.client_id
                                              AND Cl.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Agent Agent ON Agent.agent_id = Emp.agent_id
                                                AND Agent.is_deleted = 0
      LEFT OUTER JOIN Capspay.Sys_Security_User Usr ON Usr.security_user_id = Emp_m.updated_by
                                                       AND Usr.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address Emp_perm_addr ON Emp_perm_addr.eor_employee_id = Emp.eor_employee_id
                                                                       AND Emp_perm_addr.is_deleted = 0
                                                                       AND Emp_perm_addr.addr_type = 'P'
                                                                       AND Emp_perm_addr.is_latest = 1
      LEFT OUTER JOIN Capspay.Sys_Security_User Perm_addr_usr ON Perm_addr_usr.security_user_id = Emp_perm_addr.updated_by
                                                                 AND Perm_addr_usr.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address Emp_mailing_addr ON Emp_mailing_addr.eor_employee_id = Emp.eor_employee_id
                                                                          AND Emp_mailing_addr.is_deleted = 0
                                                                          AND Emp_mailing_addr.is_latest = 1
																		  AND Emp_mailing_addr.Addr_Type='M'
      LEFT OUTER JOIN Capspay.Sys_Security_User Mailing_addr_usr ON Mailing_addr_usr.security_user_id = Emp_mailing_addr.updated_by
                                                                    AND Mailing_addr_usr.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed Emp_w4_fed ON Emp_w4_fed.eor_employee_id = Emp.eor_employee_id
                                                                   AND Emp_w4_fed.is_deleted = 0
      LEFT OUTER JOIN (SELECT w4.eor_employee_id,
                              MAX(w4.effective_date) AS max_Effective_Date
                       FROM   Capspay.Eo_Eor_Employee_W4_Fed w4
                       WHERE  W4.effective_date <= GETDATE()
                       GROUP  BY
                        w4.eor_employee_id) latest_Emp_w4_fed_match ON latest_Emp_w4_fed_match.eor_employee_id = Emp_w4_fed.eor_employee_id
                                                                       AND latest_Emp_w4_fed_match.max_effective_date = Emp_w4_fed.effective_date
      LEFT OUTER JOIN Capspay.Sys_Security_User Emp_w4_fed_usr ON Emp_w4_fed_usr.security_user_id = Emp_w4_fed.updated_by
                                                                  AND Emp_w4_fed_usr.is_deleted = 0
      WHERE           emp.eor_id = @P_Eor_Id
                      AND emp.eor_employee_id = @P_Eor_Employee_Id
                      AND Emp_m.is_deleted = 0
  END

Go 
