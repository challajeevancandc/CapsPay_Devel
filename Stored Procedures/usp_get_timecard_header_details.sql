DROP PROCEDURE [CapsPay].[usp_get_timecard_header_details]
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_details] @P_Client_Id       INT,
                                                         @P_Project_Id      INT,
                                                         @P_Batch_Id        BIGINT,
                                                         @P_Eor_Id          TINYINT,
                                                         @P_Eor_Employee_Id INT,
                                                         @P_Tch_Id          BIGINT,
                                                         @P_Ssn             VARCHAR(10)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT          Proj_emp.project_id AS projectId,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL
                          AND Tch.timecard_header_id = @P_Tch_Id, 5, 
					 IIF(Proj_emp.project_id = @P_Project_Id
                                                                         AND Tch.timecard_header_id IS NOT NULL, 4, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                                                        AND Tch.timecard_header_id IS NULL, 3,
                                                                                                                    IIF(Proj_emp.project_id IS NOT NULL
                                                                                                                        AND Cl_emp.client_id = @P_Client_Id, 2,
                                                                                                                    IIF (Cl_emp.client_id = @P_Client_Id, 1, 0)
                                                                                                                    ))))
                      AS Sorter,
                      Cl_emp.last_name AS lastName,
                      Cl_emp.first_name AS firstName,
                      Cl_emp.ssn AS ssn,
				  CONCAT(COALESCE(emp_addr.addr_line_1, ''), ' ',
		               COALESCE(emp_addr.addr_line_2, ''), ' ',
		               COALESCE(emp_addr.city, ''), ' ', COALESCE(emp_addr.state, ''),
		               ' ', COALESCE(emp_addr.zip, '')) fullAddress,
				  emp_type.employee_type AS employeeTypeName,
				  eo_lo_corp.corp_name AS corporationName,
                      Un.union_id AS unionId,
                      Sched.schedule_code AS scheduleCode,
                      Cl_emp.employee_id AS employeeId,
                      Proj_emp.project_employee_id AS projectEmployeeId,
                      Proj_emp.union_contract_id AS contractUnionId,
                      Proj_emp.schedule_id AS scheduleId,
                      Proj_emp.wcomp_type_code AS wcompCode,
                      Sched.is_exempt_ind AS overtimeExempt,
                      Proj_emp.is_restrict_to_8_per_day AS restrictTo8Perday,
                      Proj_emp.is_allow_pay_below_scale AS isAllowpayBelowScale,
                      Proj_emp.is_deleted AS isProjectEmployeeDeteled,
                      Proj_emp.update_count AS projectEmployeeUpdateCount,
                      Occ.update_count AS occupationUpdateCount,
                      Proj_emp.updated_by AS projectEmployeeUpdateUser,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.pay_rate, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                    AND Tch.timecard_header_id IS NULL, Occ.pay_rate, 0)) AS payRate,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.rate_units, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                      AND Tch.timecard_header_id IS NULL, Occ.rate_units, '')) AS rateUnit,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Sched_occ.occ_code, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                          AND Tch.timecard_header_id IS NULL, Sched_occ.occ_code, '')) AS occupationCode,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Sched_occ.[description], IIF(Proj_emp.project_id = @P_Project_Id
                                                                                               AND Tch.timecard_header_id IS NULL, Sched_occ.[description], '')) AS jobTitle,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.hourly_ot_rate, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                          AND Tch.timecard_header_id IS NULL, Occ.hourly_ot_rate, 0)) AS hourlyOTRate,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.min_call_hrs, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                        AND Tch.timecard_header_id IS NULL, Occ.min_call_hrs, 0)) AS minCallHours,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.guarantee_hours, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                           AND Tch.timecard_header_id IS NULL, Occ.guarantee_hours, 0)) AS guaranteeHours,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.guarantee_days, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                          AND Tch.timecard_header_id IS NULL, Occ.guarantee_days, 0)) AS guaranteeDays,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.is_pay_premium_ot, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                             AND Tch.timecard_header_id IS NULL, Occ.is_pay_premium_ot, 0)) AS isPayPremiumOt,
                      IIF(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.ot_premium_based_on, IIF(Proj_emp.project_id = @P_Project_Id
                                                                                               AND Tch.timecard_header_id IS NULL, Occ.ot_premium_based_on, 0)) AS isPayPremiumOTBasedOn,
                      0 AS isAllowPartialWorkWeek,
                      Pb.batch_id AS batchId,
                      Pb.is_cfwt_exempt AS isCfwtExempt,
                     -- Pb.is_cfwt_exempt AS Iscfwtexemptforbatch
				 emp.Eor_Employee_Id AS eorEmployeeId,
				 occ.Occupation_Id AS occupationId,
				 tch.Hourly_Pay_Rate AS hourlyPayRate
      FROM            Capspay.Em_Employee cl_emp WITH (NOLOCK)
      LEFT JOIN       Capspay.Em_Project_Employee proj_emp WITH (NOLOCK) ON Proj_emp.employee_id = Cl_emp.employee_id
                                                                            AND Proj_emp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project proj WITH (NOLOCK) ON Proj.project_id = Proj_emp.project_id
                                                               AND Proj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont WITH (NOLOCK) ON Proj_emp.union_contract_id = Un_cont.union_contract_id
                                                                         AND Un_cont.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Union_Local un WITH (NOLOCK) ON Un.union_local_id = Un_cont.union_local_id
                                                                 AND Un.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule sched WITH (NOLOCK) ON Sched.schedule_id = Proj_emp.schedule_id
                                                                 AND Sched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_Batch pb WITH (NOLOCK) ON Pb.project_id = Proj_emp.project_id
                                                           AND Pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Em_Occupation occ WITH (NOLOCK) ON Occ.project_employee_id = Proj_emp.project_employee_id
                                                                 AND Occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header Tch WITH (NOLOCK) ON Tch.is_deleted = 0
                                                                      AND Occ.occupation_id = Tch.occupation_id
                                                                      AND Tch.batch_id = Pb.batch_id
                                                                      AND Proj_emp.project_employee_id = Tch.project_employee_id
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee emp WITH (NOLOCK) ON Cl_emp.eor_employee_id = Emp.eor_employee_id
                                                                   AND Emp.is_deleted = 0
	 LEFT JOIN CapsPay.eo_eor_employee_address emp_addr WITH ( NOLOCK ) ON emp_addr.eor_employee_id = emp.eor_employee_id
		                                                              AND emp_addr.addr_type = 'P'
		                                                              AND emp_addr.effective_date = ( SELECT
		                                                              MAX(effective_date)
		                                                              FROM
		                                                              CapsPay.eo_eor_employee_address addr2
		                                                              WHERE
		                                                              addr2.eor_employee_id = emp.eor_employee_id
		                                                              AND addr2.addr_type = 'P'
		                                                              )
	 LEFT JOIN CapsPay.aa_employee_type emp_type WITH ( NOLOCK ) ON emp_type.employee_type_id = emp.employee_type_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eo_lo_corp WITH (NOLOCK) ON Eo_lo_corp.eor_loan_out_corp_id = Emp.eor_loan_out_corp_id
                                                                               AND Eo_lo_corp.is_deleted = 0
      WHERE           Cl_emp.is_deleted = 0
                      AND Cl_emp.ssn = @P_Ssn
                     -- AND Pb.batch_id = @P_Batch_Id
                      AND emp.eor_id = @P_Eor_Id
                      AND emp.eor_employee_id = @P_Eor_Employee_Id
      ORDER           BY
        sorter DESC,
        COALESCE(Tch.start_of_week, '2000-01-01') DESC,
        Proj_emp.updated_on DESC,
        Occ.updated_on DESC,
        Proj_emp.project_employee_id OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY
  END


GO


