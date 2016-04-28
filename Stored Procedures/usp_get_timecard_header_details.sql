DROP PROCEDURE [CapsPay].[usp_get_timecard_header_details]

Go

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_details] @P_Client_Id       INT,
                                                             @P_Project_Id      INT,
                                                             --@P_Batch_Id        BIGINT,
                                                             @P_Eor_Id          TINYINT,
                                                             @P_Eor_Employee_Id INT,
                                                             @P_Tch_Id          BIGINT,
                                                             @P_Ssn             VARCHAR(10)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT          Proj_emp.Project_id AS Projectid,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL
                          AND Tch.Timecard_header_id = @P_Tch_Id, 5, iif(Proj_emp.Project_id = @P_Project_Id
                                                                         AND Tch.Timecard_header_id IS NOT NULL, 4, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                                                        AND Tch.Timecard_header_id IS NULL, 3,
                                                                                                                    iif(Proj_emp.Project_id IS NOT NULL
                                                                                                                        AND Cl_emp.Client_id = @P_Client_Id, 2,
                                                                                                                    iif (Cl_emp.Client_id = @P_Client_Id, 1, 0)
                                                                                                                    ))))
                      AS Sorter,
                      isnull(Cl_emp.Last_name,Emp_m.Last_name) AS Lastname,
                      isnull(Cl_emp.First_name,Emp_m.First_name) AS Firstname,
                      isnull(Cl_emp.Ssn,Emp_m.Ssn) AS Ssn,
                      concat(COALESCE(Emp_addr.Addr_line_1, ''), ' ', COALESCE(Emp_addr.Addr_line_2, ''), ' ', COALESCE(Emp_addr.City, ''), ' ', COALESCE(Emp_addr.State, ''), ' ',
                      COALESCE(Emp_addr.Zip, '')
                      ) Fulladdress,
                      Emp_type.Employee_type AS Employeetypename,
                      Eo_lo_corp.Corp_name AS Corporationname,
                      Un.Union_id AS Unionid,
                      Sched.Schedule_code AS Schedulecode,
                      Cl_emp.Employee_id AS Employeeid,
                      Proj_emp.Project_employee_id AS Projectemployeeid,
                      Proj_emp.Union_contract_id AS Contractunionid,
                      Proj_emp.Schedule_id AS Scheduleid,
                      Proj_emp.Wcomp_type_code AS Wcompcode,
                      Sched.Is_exempt_ind AS Overtimeexempt,
                      Proj_emp.Is_restrict_to_8_per_day AS Restrictto8perday,
                      Proj_emp.Is_allow_pay_below_scale AS Isallowpaybelowscale,
                      Proj_emp.Is_deleted AS Isprojectemployeedeteled,
                      Proj_emp.Update_count AS Projectemployeeupdatecount,
                      Occ.Update_count AS Occupationupdatecount,
                      Proj_emp.Updated_by AS Projectemployeeupdateuser,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Pay_rate, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                    AND Tch.Timecard_header_id IS NULL, Occ.Pay_rate, 0)) AS Payrate,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Rate_units, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                      AND Tch.Timecard_header_id IS NULL, Occ.Rate_units, '')) AS Rateunit,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, tc_sched_occ.Occ_code, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                          AND Tch.Timecard_header_id IS NULL, Sched_occ.Occ_code, '')) AS Occupationcode,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, tc_sched_occ.[description], iif(Proj_emp.Project_id = @P_Project_Id
                                                                                               AND Tch.Timecard_header_id IS NULL, Sched_occ.[description], '')) AS Jobtitle,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Hourly_ot_rate, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                          AND Tch.Timecard_header_id IS NULL, Occ.Hourly_ot_rate, 0)) AS Hourlyotrate,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Min_call_hrs, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                        AND Tch.Timecard_header_id IS NULL, Occ.Min_call_hrs, 0)) AS Mincallhours,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Guarantee_hours, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                           AND Tch.Timecard_header_id IS NULL, Occ.Guarantee_hours, 0)) AS Guaranteehours,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Guarantee_days, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                          AND Tch.Timecard_header_id IS NULL, Occ.Guarantee_days, 0)) AS Guaranteedays,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Is_pay_premium_ot, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                             AND Tch.Timecard_header_id IS NULL, Occ.Is_pay_premium_ot, 0)) AS Ispaypremiumot,
                      iif(Proj_emp.Project_id = @P_Project_Id
                          AND Tch.Timecard_header_id IS NOT NULL, Tch.Ot_premium_based_on, iif(Proj_emp.Project_id = @P_Project_Id
                                                                                               AND Tch.Timecard_header_id IS NULL, Occ.Ot_premium_based_on, 0)) AS Paypremiumotbasedon,
                      0 AS Isallowpartialworkweek,
                      Pb.Batch_id AS Batchid,
                      Pb.Is_cfwt_exempt AS Iscfwtexempt,
                      -- Pb.is_cfwt_exempt AS Iscfwtexemptforbatch
                      Emp.Eor_employee_id AS Eoremployeeid,
                      Occ.Occupation_id AS Occupationid,
                      Tch.Hourly_pay_rate AS Hourlypayrate
      FROM            Capspay.Eo_eor_employee emp
	  LEFT OUTER JOIN Capspay.Em_employee cl_emp ON Cl_emp.Eor_employee_id = Emp.Eor_employee_id AND Cl_emp.Is_deleted=0
      LEFT JOIN       Capspay.Em_project_employee proj_emp  ON Proj_emp.Employee_id = Cl_emp.Employee_id
                                                                            AND Proj_emp.Is_deleted = 0
																			AND Cl_emp.Client_id = @P_Client_Id
                                                                            AND Proj_emp.Project_id = @P_Project_Id
      LEFT OUTER JOIN Capspay.Cl_project proj  ON Proj.Project_id = Proj_emp.Project_id
                                                               AND Proj.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_union_contract un_cont  ON Proj_emp.Union_contract_id = Un_cont.Union_contract_id
                                                                         AND Un_cont.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_union_local un  ON Un.Union_local_id = Un_cont.Union_local_id
                                                                 AND Un.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_schedule sched  ON Sched.Schedule_id = Proj_emp.Schedule_id
                                                                 AND Sched.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_batch pb  ON Pb.Project_id = Proj_emp.Project_id
                                                           AND Pb.Is_deleted = 0
	 LEFT OUTER JOIN Capspay.Em_occupation occ  ON Occ.Project_employee_id = Proj_emp.Project_employee_id
                                                                 AND Occ.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_timecard_header Tch  ON Tch.Is_deleted = 0
                                                                      AND Occ.Occupation_id = Tch.Occupation_id
                                                                      AND Tch.Batch_id = Pb.Batch_id
                                                                      AND Proj_emp.Project_employee_id = Tch.Project_employee_id
      LEFT OUTER JOIN Capspay.Hg_schedule_occupation sched_occ  ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                                AND Sched_occ.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Em_occupation tc_occ  ON tc_occ.Occupation_Id = tch.Occupation_Id
                                                                 AND tc_occ.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_schedule_occupation tc_sched_occ  ON tc_sched_occ.Schedule_occupation_id = tc_Occ.Schedule_occupation_id
                                                                                AND tc_Sched_occ.Is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_eor_employee_master emp_m ON Emp_m.Eor_employee_master_id = Emp.Eor_employee_master_id AND Emp_m.Is_deleted=0
      LEFT JOIN       Capspay.Eo_eor_employee_address emp_addr WITH ( Nolock ) ON Emp_addr.Eor_employee_id = Emp.Eor_employee_id
                                                                                  AND Emp_addr.Addr_type = 'P'
                                                                                  AND Emp_addr.Is_latest = 1
      LEFT JOIN       Capspay.Aa_employee_type emp_type WITH ( Nolock ) ON Emp_type.Employee_type_id = Emp.Employee_type_id
      LEFT OUTER JOIN Capspay.Eo_eor_loan_out_corp eo_lo_corp  ON Eo_lo_corp.Eor_loan_out_corp_id = Emp.Eor_loan_out_corp_id
                                                                               AND Eo_lo_corp.Is_deleted = 0
      WHERE           Emp.Is_deleted = 0
                      AND Emp_m.Ssn = @P_Ssn
                      AND Emp.Eor_id = @P_Eor_Id
                      AND Emp.Eor_employee_id = @P_Eor_Employee_Id
      ORDER           BY
        Sorter DESC,
        COALESCE(Tch.Start_of_week, '2000-01-01') DESC,
        Proj_emp.Updated_on DESC,
        Occ.Updated_on DESC,
        Proj_emp.Project_employee_id Offset 0 Rows FETCH Next 5 Rows Only
  END
Go