SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_eor_employee_details] (@P_Eor_Id          TINYINT,
                                                           @P_Eor_Employee_Id INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT          DISTINCT
                      Emp.eor_employee_id AS eorEmployeeId,
                      Emp.eor_id AS eorId,
                      Emp_m.eor_employee_master_id AS eorEmployeeMasterId,
                      Emp_m.ssn AS ssn,
					  Emp_m.alternate_employee_id AS alternateEmployeeID,
                      Emp.[status] AS employeeStatus,
                      emp.eor_loan_out_corp_id AS eorEmployeeCorporationId,
                      Emp.term_date AS termDate,
                      Emp_m.last_name AS lastName,
                      Emp_m.first_name AS firstName,
                      IIF(Emp_m.middle_initial = '' OR Emp_m.middle_initial = ' ', NULL, Emp_m.middle_initial) AS middleInitial,
                      Emp_m.gender AS gender,
                      Emp_m.citizen_status AS citizenStatus,
                      Emp_type.employee_type_id AS employeeTypeId,
                      Emp_type.employee_type AS employeeType,
                      Emp_type.is_allow_fed_w4_override AS isAllowFedW4Override,
                      Emp.nra_expiry_date AS nraExpiryDate,
                      Emp_m.birth_date AS birthDate,
                      Emp.eor_hire_date AS eorHireDate,
                      IIF(Emp_m.ethnicity = '' OR Emp_m.ethnicity = ' ', NULL, Emp_m.ethnicity) AS ethnicity,
                      IIF(Emp_m.email = '' OR Emp_m.email = ' ', NULL, Emp_m.email) AS email,
                      IIF(Emp_m.phone1 = '' OR Emp_m.phone1 = ' ', NULL, Emp_m.phone1) AS phone1,
                      IIF(Emp_m.phone2 = '' OR Emp_m.phone2 = ' ', NULL, Emp_m.phone2) AS phone2,
                      ISNULL(Emp.is_pay_to_agent, 0) AS isPayToAgent,
                      Agent.agent_id AS agentId,
                      Agent.agent_name AS agentName,
                      Agent.agent_num AS agentNum,
                      IIF(Emp.warning_message = '' OR Emp.warning_message = ' ', NULL, Emp.warning_message) AS warningMessage,
                      Emp.pay_frequency AS payFrequency,
                      ISNULL(Emp.is_expense_on_sep_check, 0) AS isExpenseOnSepCheck,
                      IIF(Emp.check_memo = '' OR Emp.check_memo = ' ', NULL, Emp.check_memo)  AS checkMemo,
                      IIF(Emp_m.home_venue = '' OR Emp_m.home_venue = ' ', NULL, Emp_m.home_venue) AS homeVenue,
                      IIF(Emp_m.home_division = '' OR Emp_m.home_division = ' ', NULL, Emp_m.home_division) AS homeDivision,
                      IIF(Emp_m.home_department = '' OR Emp_m.home_department = ' ', NULL, Emp_m.home_department) AS homeDepartment,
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
                      IIF(Emp_perm_addr.addr_line_1 = '' OR Emp_perm_addr.addr_line_1 = ' ', NULL, Emp_perm_addr.addr_line_1) AS pAddressLine1,
                      IIF(Emp_perm_addr.addr_line_2 = '' OR Emp_perm_addr.addr_line_2 = ' ', NULL, Emp_perm_addr.addr_line_2) AS pAddressLine2,
                      IIF(Emp_perm_addr.city = '' OR Emp_perm_addr.city = ' ', NULL, Emp_perm_addr.city) AS pCity,
                      IIF(Emp_perm_addr.[state] = '' OR Emp_perm_addr.[state] = ' ', NULL, Emp_perm_addr.[state]) AS pState,
                      IIF(Emp_perm_addr.country = '' OR Emp_perm_addr.country = ' ', NULL, Emp_perm_addr.country) AS pCountry,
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
                      IIF(Emp_mailing_addr.addr_line_1 = '' OR Emp_mailing_addr.addr_line_1 = ' ', NULL, Emp_mailing_addr.addr_line_1) AS mailingAddressLine1,
                      IIF(Emp_mailing_addr.addr_line_2 = '' OR Emp_mailing_addr.addr_line_2 = ' ', NULL, Emp_mailing_addr.addr_line_2) AS mailingAddressLine2,
                      IIF(Emp_mailing_addr.city = '' OR Emp_mailing_addr.city = ' ', NULL, Emp_mailing_addr.city) AS mailingCity,
                      IIF(Emp_mailing_addr.[state] = '' OR Emp_mailing_addr.[state] = ' ', NULL, Emp_mailing_addr.[state]) AS mailingState,
                      IIF(Emp_mailing_addr.country = '' OR Emp_mailing_addr.country = ' ', NULL, Emp_mailing_addr.country) AS mailingCountry,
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
                      ISNULL(Emp_w4_fed.is_fwt_exempt, 0) AS w4FederalIsFwtExempt,
                      Emp_w4_fed.exempt_expiry AS w4FederalExemptExpiry,
                      ISNULL(Emp_w4_fed.is_sui_res_state, 0) AS w4FederalIsSuiResState,
                      ISNULL(Emp_w4_fed.is_specify_sui_state, 0) AS w4FederalIsSpecifySuiState,
                      IIF(Emp_w4_fed.sui_state = '' OR Emp_w4_fed.sui_state = ' ', NULL, Emp_w4_fed.sui_state) AS w4FederalSuiState,
                      Emp_w4_fed.effective_date AS w4FederalEffectiveDate,
                      ISNULL(Emp_w4_fed.is_irs_status_lock, 0) AS w4FederalIsIrsStatusLock,
                      Emp_w4_fed.is_deleted AS w4FederalDeleted,
                      Emp_w4_fed.update_count AS w4FederalUpdateCount,
                      Emp_w4_fed_usr.[user_id] AS w4FederalUserId,
                      Emp_w4_fed.updated_on AS w4FederalUpdateDatetime,
					  --Current W4 Fed Fields
                      Cur_Emp_w4_fed.eor_employee_w4_fed_id AS eorEmployeeCurrentW4FederalId,
                      Cur_Emp_w4_fed.filing_status AS currentW4FederalFilingStatus,
                      Cur_Emp_w4_fed.additional_wh AS currentW4FederalExtraWithholding,
					  Cur_Emp_w4_fed.dependent_amounts AS currentW4FederalDependentAmounts,
					  Cur_Emp_w4_fed.other_income AS currentW4FederalOtherIncome,
					  Cur_Emp_w4_fed.deductions AS currentW4FederalDeductions,
					  ISNULL(Cur_Emp_w4_fed.is_multiple_jobs, 0) AS currentW4FederalIsMultipleJobs,
                      ISNULL(Cur_Emp_w4_fed.is_fwt_exempt, 0) AS currentW4FederalIsFwtExempt,
                      Cur_Emp_w4_fed.exempt_expiry AS currentW4FederalExemptExpiry,
                      ISNULL(Cur_Emp_w4_fed.is_sui_res_state, 0) AS currentW4FederalIsSuiResState,
                      ISNULL(Cur_Emp_w4_fed.is_specify_sui_state, 0) AS currentW4FederalIsSpecifySuiState,
                      IIF(Cur_Emp_w4_fed.sui_state = '' OR Cur_Emp_w4_fed.sui_state = ' ', NULL, Cur_Emp_w4_fed.sui_state) AS currentW4FederalSuiState,
                      Cur_Emp_w4_fed.effective_date AS currentW4FederalEffectiveDate,
                      COALESCE(Cur_Emp_w4_fed.is_irs_status_lock, Emp_w4_fed.is_irs_status_lock,0) AS currentW4FederalIsIrsStatusLock,
                      Cur_Emp_w4_fed.is_deleted AS currentW4FederalDeleted,
                      Cur_Emp_w4_fed.update_count AS currentW4FederalUpdateCount,
                      Cur_Emp_w4_fed_usr.[user_id] AS currentW4FederalUserId,
                      Cur_Emp_w4_fed.updated_on AS currentW4FederalUpdateDatetime,
					  Cur_Emp_w4_fed.is_current_w4_federal AS isCurrentW4Federal,
					  COALESCE(emp.Is_Direct_Deposit,0) AS isDirectDeposit,
					  IIF(ps.Pay_Sheet_Id IS NOT NULL,1,0) AS isEmployeePaid,
					  COALESCE(emp.Is_Completed_I9_Received,0) AS isCompletedI9Received,
					  ISNULL(Emp.Is_W9_Received, 0) AS isW9Received,
					  ISNULL(Cur_Emp_w4_fed.Include_GTL_Income_In_FIT, 0) AS includeGTLIncomeInFIT,
					  Emp.Last_W9_Verified_Date AS lastW9VerifiedDate,
					  Emp_m.Paystub_Notification_Opt_In AS paystubNotificationOptIn,
					  Cur_Emp_w4_fed.Job_Pension_Total AS currentW4FederalJobPensionTotal,
					  Emp.Corporation_Type_Id AS corpType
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
                                                                          AND Emp_mailing_addr.addr_type = 'M'
      LEFT OUTER JOIN Capspay.Sys_Security_User Mailing_addr_usr ON Mailing_addr_usr.security_user_id = Emp_mailing_addr.updated_by
                                                                    AND Mailing_addr_usr.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed Emp_w4_fed ON Emp_w4_fed.eor_employee_id = Emp.eor_employee_id
                                                                   AND Emp_w4_fed.is_deleted = 0
																   AND Emp_w4_fed.is_current_w4_federal = 0
                                                                   AND Emp_w4_fed.is_latest = 1
      LEFT OUTER JOIN Capspay.Sys_Security_User Emp_w4_fed_usr ON Emp_w4_fed_usr.security_user_id = Emp_w4_fed.updated_by
                                                                  AND Emp_w4_fed_usr.is_deleted = 0
	  LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed Cur_Emp_w4_fed ON Cur_Emp_w4_fed.eor_employee_id = Emp.eor_employee_id
                                                                   AND Cur_Emp_w4_fed.is_deleted = 0
																   AND Cur_Emp_w4_fed.is_current_w4_federal = 1
                                                                   AND Cur_Emp_w4_fed.is_latest = 1
      LEFT OUTER JOIN Capspay.Sys_Security_User Cur_Emp_w4_fed_usr ON Cur_Emp_w4_fed_usr.security_user_id = Cur_Emp_w4_fed.updated_by
                                                                  AND Cur_Emp_w4_fed_usr.is_deleted = 0
	  LEFT JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = Emp.Eor_Employee_Id AND ps.Is_Deleted = 0  AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
      WHERE           emp.eor_id = @P_Eor_Id
                      AND emp.eor_employee_id = @P_Eor_Employee_Id
                      AND Emp_m.is_deleted = 0
  END
GO
