DROP PROCEDURE Capspay.[usp_get_eor_employee_details]
GO
CREATE PROCEDURE Capspay.[usp_get_eor_employee_details] (@P_Eor_Id          TINYINT,
                                                       @P_Eor_Employee_Id INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT          emp.eor_employee_id,
				  Emp_m.ssn,
                      Emp_m.[status],
                      Emp.term_date,
                      Emp_m.last_name,
                      Emp_m.first_name,
                      Emp_m.middle_initial,
                      Emp_m.gender,
                      Emp_m.citizen_status,
                      Emp_type.employee_type_id,
                      Emp_type.employee_type,
                      Emp_m.nra_expiry_date,
                      Emp_m.birth_date,
                      Emp.eor_hire_date,
                      Emp_m.ethnicity,
                      Emp_m.email,
                      Emp_m.phone1,
                      Emp_m.phone2,
                      Emp.is_pay_to_agent,
                      Agent.agent_id,
                      Agent.agent_name,
                      Emp.warning_message,
                      Emp.pay_frequency,
                      Emp.is_expense_on_sep_check,
                      Emp.check_memo,
                      Emp_m.home_venue,
                      Emp_m.home_division,
                      Emp_m.home_department,
                      Eor_cl_rehire.client_id,
                      Cl.client_name,
                      Eor_cl_rehire.client_hire_date,
                      Eor_cl_rehire.rehire_date,
                      Usr.[user_id],
                      Emp_m.updated_on,
                      --Address Fields
                      Emp_perm_addr.eor_employee_address_id,
                      Emp_perm_addr.addr_line_1,
                      Emp_perm_addr.addr_line_2,
                      Emp_perm_addr.city,
                      Emp_perm_addr.[state],
                      Emp_perm_addr.country,
                      Emp_perm_addr.zip,
                      Emp_perm_addr.addr_geocode,
                      Perm_addr_usr.[user_id],
                      Emp_perm_addr.updated_on,
                      Emp_mailing_addr.addr_line_1,
                      Emp_mailing_addr.addr_line_2,
                      Emp_mailing_addr.city,
                      Emp_mailing_addr.[state],
                      Emp_mailing_addr.country,
                      Emp_mailing_addr.zip,
                      Emp_mailing_addr.addr_geocode,
                      Mailing_addr_usr.[user_id],
                      Emp_mailing_addr.updated_on,
                      --W4 Fed Fields
                      Emp_w4_fed.filing_status,
                      Emp_w4_fed.num_allowances,
                      Emp_w4_fed.additional_wh,
                      Emp_w4_fed.is_fwt_exempt,
                      Emp_w4_fed.exempt_expiry,
                      Emp_w4_fed.is_sui_res_state,
                      Emp_w4_fed.is_specify_sui_state,
                      Emp_w4_fed.sui_state,
                      Emp_w4_fed.effective_date,
                      Emp_w4_fed_usr.[user_id],
                      Emp_w4_fed.updated_on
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
