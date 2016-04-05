DROP PROCEDURE [CapsPay].[usp_get_timecard_header_details]

Go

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
      SELECT          Proj_emp.project_id AS Projectid,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL
                          AND Tch.timecard_header_id = @P_Tch_Id, 5, iif(Proj_emp.project_id = @P_Project_Id
                                                                         AND Tch.timecard_header_id IS NOT NULL, 4, iif(Proj_emp.project_id = @P_Project_Id
                                                                                                                        AND Tch.timecard_header_id IS NULL, 3,
                                                                                                                    iif(Proj_emp.project_id IS NOT NULL
                                                                                                                        AND Cl_emp.client_id = @P_Client_Id, 2,
                                                                                                                    iif (Cl_emp.client_id = @P_Client_Id, 1, 0)
                                                                                                                    ))))
                      AS Sorter,
                      Cl_emp.last_name AS Lastname,
                      Cl_emp.first_name AS Firstname,
                      Cl_emp.ssn AS Ssn,
                      concat(COALESCE(Emp_addr.addr_line_1, ''), ' ', COALESCE(Emp_addr.addr_line_2, ''), ' ', COALESCE(Emp_addr.city, ''), ' ', COALESCE(Emp_addr.state, ''), ' ',
                      COALESCE(Emp_addr.zip, '')
                      ) Fulladdress,
                      Emp_type.employee_type AS Employeetypename,
                      Eo_lo_corp.corp_name AS Corporationname,
                      Un.union_id AS Unionid,
                      Sched.schedule_code AS Schedulecode,
                      Cl_emp.employee_id AS Employeeid,
                      Proj_emp.project_employee_id AS Projectemployeeid,
                      Proj_emp.union_contract_id AS Contractunionid,
                      Proj_emp.schedule_id AS Scheduleid,
                      Proj_emp.wcomp_type_code AS Wcompcode,
                      Sched.is_exempt_ind AS Overtimeexempt,
                      Proj_emp.is_restrict_to_8_per_day AS Restrictto8perday,
                      Proj_emp.is_allow_pay_below_scale AS Isallowpaybelowscale,
                      Proj_emp.is_deleted AS Isprojectemployeedeteled,
                      Proj_emp.update_count AS Projectemployeeupdatecount,
                      Occ.update_count AS Occupationupdatecount,
                      Proj_emp.updated_by AS Projectemployeeupdateuser,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.pay_rate, iif(Proj_emp.project_id = @P_Project_Id
                                                                                    AND Tch.timecard_header_id IS NULL, Occ.pay_rate, 0)) AS Payrate,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.rate_units, iif(Proj_emp.project_id = @P_Project_Id
                                                                                      AND Tch.timecard_header_id IS NULL, Occ.rate_units, '')) AS Rateunit,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Sched_occ.occ_code, iif(Proj_emp.project_id = @P_Project_Id
                                                                                          AND Tch.timecard_header_id IS NULL, Sched_occ.occ_code, '')) AS Occupationcode,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Sched_occ.[description], iif(Proj_emp.project_id = @P_Project_Id
                                                                                               AND Tch.timecard_header_id IS NULL, Sched_occ.[description], '')) AS Jobtitle,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.hourly_ot_rate, iif(Proj_emp.project_id = @P_Project_Id
                                                                                          AND Tch.timecard_header_id IS NULL, Occ.hourly_ot_rate, 0)) AS Hourlyotrate,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.min_call_hrs, iif(Proj_emp.project_id = @P_Project_Id
                                                                                        AND Tch.timecard_header_id IS NULL, Occ.min_call_hrs, 0)) AS Mincallhours,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.guarantee_hours, iif(Proj_emp.project_id = @P_Project_Id
                                                                                           AND Tch.timecard_header_id IS NULL, Occ.guarantee_hours, 0)) AS Guaranteehours,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.guarantee_days, iif(Proj_emp.project_id = @P_Project_Id
                                                                                          AND Tch.timecard_header_id IS NULL, Occ.guarantee_days, 0)) AS Guaranteedays,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.is_pay_premium_ot, iif(Proj_emp.project_id = @P_Project_Id
                                                                                             AND Tch.timecard_header_id IS NULL, Occ.is_pay_premium_ot, 0)) AS Ispaypremiumot,
                      iif(Proj_emp.project_id = @P_Project_Id
                          AND Tch.timecard_header_id IS NOT NULL, Tch.ot_premium_based_on, iif(Proj_emp.project_id = @P_Project_Id
                                                                                               AND Tch.timecard_header_id IS NULL, Occ.ot_premium_based_on, 0)) AS Paypremiumotbasedon,
                      0 AS Isallowpartialworkweek,
                      Pb.batch_id AS Batchid,
                      Pb.is_cfwt_exempt AS Iscfwtexempt,
                      -- Pb.is_cfwt_exempt AS Iscfwtexemptforbatch
                      Emp.eor_employee_id AS Eoremployeeid,
                      Occ.occupation_id AS Occupationid,
                      Tch.hourly_pay_rate AS Hourlypayrate
      FROM            Capspay.Em_Employee cl_emp WITH (Nolock)
      LEFT JOIN       Capspay.Em_Project_Employee proj_emp WITH (Nolock) ON Proj_emp.employee_id = Cl_emp.employee_id
                                                                            AND Proj_emp.is_deleted = 0
                                                                            AND Proj_emp.project_id = @P_Project_Id
      LEFT OUTER JOIN Capspay.Cl_Project proj WITH (Nolock) ON Proj.project_id = Proj_emp.project_id
                                                               AND Proj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont WITH (Nolock) ON Proj_emp.union_contract_id = Un_cont.union_contract_id
                                                                         AND Un_cont.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Union_Local un WITH (Nolock) ON Un.union_local_id = Un_cont.union_local_id
                                                                 AND Un.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule sched WITH (Nolock) ON Sched.schedule_id = Proj_emp.schedule_id
                                                                 AND Sched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_Batch pb WITH (Nolock) ON Pb.project_id = Proj_emp.project_id
                                                           AND Pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Em_Occupation occ WITH (Nolock) ON Occ.project_employee_id = Proj_emp.project_employee_id
                                                                 AND Occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header Tch WITH (Nolock) ON Tch.is_deleted = 0
                                                                      AND Occ.occupation_id = Tch.occupation_id
                                                                      AND Tch.batch_id = Pb.batch_id
                                                                      AND Proj_emp.project_employee_id = Tch.project_employee_id
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ WITH (Nolock) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee emp WITH (Nolock) ON Cl_emp.eor_employee_id = Emp.eor_employee_id
                                                                   AND Emp.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee_Address emp_addr WITH ( Nolock ) ON Emp_addr.eor_employee_id = Emp.eor_employee_id
                                                                                  AND Emp_addr.addr_type = 'P'
                                                                                  AND Emp_addr.is_latest = 1
      LEFT JOIN       Capspay.Aa_Employee_Type emp_type WITH ( Nolock ) ON Emp_type.employee_type_id = Emp.employee_type_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eo_lo_corp WITH (Nolock) ON Eo_lo_corp.eor_loan_out_corp_id = Emp.eor_loan_out_corp_id
                                                                               AND Eo_lo_corp.is_deleted = 0
      WHERE           Cl_emp.is_deleted = 0
                      AND Cl_emp.ssn = @P_Ssn
                      AND Cl_emp.client_id = @P_Client_Id
                      -- AND Pb.batch_id = @P_Batch_Id
                      AND Emp.eor_id = @P_Eor_Id
                      AND Emp.eor_employee_id = @P_Eor_Employee_Id
      ORDER           BY
        sorter DESC,
        COALESCE(Tch.start_of_week, '2000-01-01') DESC,
        Proj_emp.updated_on DESC,
        Occ.updated_on DESC,
        Proj_emp.project_employee_id Offset 0 Rows FETCH Next 5 Rows Only
  END

Go 
