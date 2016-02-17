DROP PROCEDURE Capspay.[usp_get_eor_employee_details]
GO
CREATE PROCEDURE Capspay.[usp_get_eor_employee_details] (@P_Eor_Id          TINYINT,
                                                       @P_Eor_Employee_Id INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT          Emp.Eor_Employee_Id AS eorEmployeeId,
					  Emp.eor_id AS eorId,
					  Emp_m.ssn AS ssn,
                      Emp_m.[status] AS employeeStatus,
                      Emp.term_date AS termDate,
                      Emp_m.last_name AS lastName,
                      Emp_m.first_name AS firstName,
                      Emp_m.middle_initial AS middleInitial,
                      Emp_m.gender AS gender,
                      Emp_m.citizen_status AS citizenStatus,
                      Emp_type.employee_type_id AS employeeTypeId,
                      Emp_type.employee_type AS employeeType,
					  Emp_type.Is_Allow_Fed_W4_Override AS isAllowFedW4Override,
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
                      Eor_cl_rehire.client_id AS clientId,
                      Cl.client_name AS clientName,
                      Eor_cl_rehire.client_hire_date AS clientHireDate,
                      Eor_cl_rehire.rehire_date AS rehireDate,
					  Emp_m.Is_Deleted AS deleted,
					  Emp_m.Update_Count AS updateCount,
					  Usr.Updated_By AS updateUser,
                      Usr.[user_id] AS userId,
                      Emp_m.updated_on AS updateDatetime,
					  emp_m.Is_Ssn_Verified AS isSsnVerified,
                      --Address Fields
                      Emp_perm_addr.eor_employee_address_id AS pEorEmployeeAddressId,
					  Emp_perm_addr.Addr_Type AS pAddressType,
					  Emp_perm_addr.Effective_Date AS pEffectiveDate,
                      Emp_perm_addr.addr_line_1 AS pAddressLine1,
                      Emp_perm_addr.addr_line_2 AS pAddressLine2,
                      Emp_perm_addr.city AS pCity,
                      Emp_perm_addr.[state] AS pState,
                      Emp_perm_addr.country AS pCountry,
                      Emp_perm_addr.zip AS pZip,
                      Emp_perm_addr.addr_geocode AS pAddressGeocode,
					  Emp_perm_addr.Municipality_Code AS pMunicipalityCode,
					  Emp_perm_addr.School_District_Code AS pSchoolDistrictCode,
					  Emp_perm_addr.Transit_District_Code AS pTransitDistrictCode,
					  Emp_perm_addr.Is_Mailing_Active AS pIsMailingActive,
					  Emp_perm_addr.Is_Deleted AS pDeleted,
					  Emp_perm_addr.Update_Count AS pUpdateCount,
                      Perm_addr_usr.[user_id] AS pUserId,
                      Emp_perm_addr.updated_on AS pUpdateDatetime,
					  --Mailing Fields
					  Emp_mailing_addr.eor_employee_address_id AS mailingEorEmployeeAddressId,
                      Emp_perm_addr.Addr_Type AS mailingAddressType,
					  Emp_perm_addr.Effective_Date AS mailingEffectiveDate,
                      Emp_mailing_addr.addr_line_1 AS mailingAddressLine1,
                      Emp_mailing_addr.addr_line_2 AS mailingAddressLine1,
                      Emp_mailing_addr.city AS mailingCity,
                      Emp_mailing_addr.[state] AS mailingState,
                      Emp_mailing_addr.country AS mailingCountry,
                      Emp_mailing_addr.zip AS mailingZip,
                      Emp_mailing_addr.addr_geocode AS mailingAddressGeocode,
                      Emp_perm_addr.Municipality_Code AS mailingMunicipalityCode,
					  Emp_perm_addr.School_District_Code AS mailingSchoolDistrictCode,
					  Emp_perm_addr.Transit_District_Code AS mailingTransitDistrictCode,
					  Emp_perm_addr.Is_Mailing_Active AS mailingIsMailingActive,
					  Emp_perm_addr.Is_Deleted AS mailingDeleted,
					  Emp_perm_addr.Update_Count AS mailingUpdateCount,
                      Mailing_addr_usr.[user_id] AS mailingUserId,
                      Emp_mailing_addr.updated_on AS mailingUpdateDatetime,
                      --W4 Fed Fields
                      Emp_w4_fed.eor_employee_w4_fed_id AS eorEmployeeW4FedId,
					  Emp_w4_fed.filing_status AS filingStatus,
                      Emp_w4_fed.num_allowances AS numAllowances,
                      Emp_w4_fed.additional_wh AS additionalWh,
                      Emp_w4_fed.is_fwt_exempt AS isFwtExempt,
                      Emp_w4_fed.exempt_expiry AS exemptExpiry,
                      Emp_w4_fed.is_sui_res_state AS isSuiResState,
                      Emp_w4_fed.is_specify_sui_state AS isSpecifySuiState,
                      Emp_w4_fed.sui_state AS suiState,
                      Emp_w4_fed.effective_date AS effectiveDate,
					  Emp_w4_fed.Is_Irs_Status_Lock AS isIrsStatusLock,
					  Emp_w4_fed.Is_Deleted AS w4FedDeleted,
					  Emp_w4_fed.Update_Count AS w4FedUpdateCount,
                      Emp_w4_fed_usr.[user_id] AS w4FedUserId,
                      Emp_w4_fed.updated_on AS w4FedUpdateDatetime
      FROM            Capspay.Eo_Eor_Employee_Master Emp_m
      INNER JOIN      Capspay.Eo_Eor_Employee Emp ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
                                                     AND Emp.is_deleted = 0
      INNER JOIN      Capspay.Aa_Employee_Type Emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
                                                           AND Emp_type.is_deleted = 0
      --INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id AND cl_emp.Is_Deleted=0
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
      LEFT OUTER JOIN Capspay.Sys_Security_User Mailing_addr_usr ON Mailing_addr_usr.security_user_id = Emp_perm_addr.updated_by
                                                                    AND Mailing_addr_usr.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed Emp_w4_fed ON Emp_w4_fed.eor_employee_id = Emp.eor_employee_id
                                                                   AND Emp_w4_fed.is_deleted = 0
      LEFT OUTER JOIN Capspay.Sys_Security_User Emp_w4_fed_usr ON Emp_w4_fed_usr.security_user_id = Emp_w4_fed.updated_by
                                                                  AND Emp_w4_fed_usr.is_deleted = 0
      WHERE           emp.eor_id = @P_Eor_Id
                      AND emp.eor_employee_id = @P_Eor_Employee_Id
  END

Go 
