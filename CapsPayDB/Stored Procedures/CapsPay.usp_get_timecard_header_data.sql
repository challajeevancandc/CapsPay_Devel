SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_data] @P_timecardHeaderId BIGINT
AS
       SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	BEGIN
    
	;with importFileReference
                    AS(
                        SELECT  fip.file_reference_id ,fip.batch_id
                        from Capspay.file_input fip 
						JOIN CapsPay.tc_timecard_header tch ON tch.Batch_Id = fip.Batch_Id AND tch.Is_Deleted=0
						where tch.timecard_header_id = @P_timecardHeaderId
                        AND fip.file_type='EXCEL_IMPORTS'
                        AND fip.file_reference_id IS NOT NULL
						AND fip.is_deleted=0
						ORDER BY fip.created_on DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY 
                    ) 
       SELECT  tch.timecard_header_id AS timecardHeaderId,
             tch.Timecard_Header_Overriden_From_Id AS timecardHeaderOverridenFromId,
               tch.batch_id AS batchId,
               proj.project_id AS projectId,
               tch.project_employee_id AS projectEmployeeId,
               tch.occupation_id AS occupationId,
               tch.timecard_header_adjusted_from_id AS timecardHeaderAdjustedFromId, 
               tcha.timecard_header_id AS timecardHeaderAdjustmentId,
               tcha.is_negative_adjustment AS isNegativeAdjustment,        
               tcha.is_adjust_billing AS isAdjustBilling,       
               tcha.is_adjust_eor AS isAdjustEOR,            
               tcha.is_void_check AS isVoidCheck,            
               tcha.is_adjust_orig_geocode AS isAdjustOrigGeocode,      
               tcha.is_adjust_pending_eor_tax AS isAdjustPendingEORTax, 
               tch.resident_geocode AS residentGeoCode,
               tch.work_period_d AS workPeriodD,
               tch.work_period_w AS workPeriodW,
               tch.work_period_bw AS workPeriodBw,
               tch.work_period_sm AS workPeriodSm,
               tch.work_period_m AS workPeriodM,
               tch.work_period_q AS workPeriodQ,
               tch.work_period_sa AS workPeriodSa,
               tch.work_period_a AS workPeriodA,
               tch.check_memo AS checkMemo,
               IIF(emp_type.employee_type_id = 2, 1, 0) AS isCorp,
               emp_type.employee_type_id AS employeeTypeId,
               tch.is_flagged AS isFlagged,
               cl.eor_id AS eorId,
               proj_emp.project_id AS projectId,
               proj.proj_name AS projectName,
               sched_occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
               sched_occ.occ_code AS occupationCode,
               sched_occ.[description] AS occupationDescription,
               sched.schedule_id AS contractUnionScheduleId,
               un_cont.union_contract_id AS contractUnionId,
               cont.contract_id AS contractId,
               cont.[contract_name] AS contractName,
               proj_emp.hire_location_id AS hireLocationId,
               proj_emp.wcomp_type_code AS wcompTypeCode,
               cl_emp.employee_id AS clientEmployeeId,
               cl_emp.client_id AS clientId,
               cl_emp.last_name AS lastName,
               cl_emp.first_name AS firstName,
               cl_emp.ssn AS ssn,
               COALESCE(tch.pay_rate, occ.pay_rate) AS payRate,
               COALESCE(tch.rate_units, occ.rate_units) AS rateUnit,
               COALESCE(tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
               COALESCE(tch.location_id, pb.location_id) AS locationId,
               COALESCE(tch.project_location_id, pb.project_location_id) AS projectLocationId,
               un.union_id AS unionId,
               tch.timecard_type_id AS timecardTypeId,
               tch.prev_timecard_type_id AS prevTypeCardTypeId,
               COALESCE(tch.start_of_week, pb.work_start_date) AS workStartWeek,
               pb.batch_status AS batchStatus,
               pb.batch_type AS batchType,
               COALESCE(pb.due_date, FORMAT(GETDATE(), 'yyyy-MM-dd')) AS dueDate,
               COALESCE(COALESCE(tch.client_prod_job_num_id,
                                 pb.client_prod_job_num_id), 0) AS clientProductionJobNumberId,
               COALESCE(tk_set_proj.tk1_name, tk_set.tk1_name) AS tk1Name,
               COALESCE(tk_set_proj.is_tk1_allow, tk_set.is_tk1_allow) AS tk1Allow,
               COALESCE(tk_set_proj.is_tk1_req, tk_set.is_tk1_req) AS tk1Req,
               COALESCE(tk_set_proj.tk2_name, tk_set.tk2_name) AS tk2Name,
               COALESCE(tk_set_proj.is_tk2_allow, tk_set.is_tk2_allow) AS tk2Allow,
               COALESCE(tk_set_proj.is_tk2_req, tk_set.is_tk2_req) AS tk2Req,
               COALESCE(tk_set_proj.tk3_name, tk_set.tk3_name) AS tk3Name,
               COALESCE(tk_set_proj.is_tk3_allow, tk_set.is_tk3_allow) AS tk3Allow,
               COALESCE(tk_set_proj.is_tk3_req, tk_set.is_tk3_req) AS tk3Req,
               COALESCE(tk_set_proj.tk4_name, tk_set.tk4_name) AS tk4Name,
               COALESCE(tk_set_proj.is_tk4_allow, tk_set.is_tk4_allow) AS tk4Allow,
               COALESCE(tk_set_proj.is_tk4_req, tk_set.is_tk4_req) AS tk4Req,
               COALESCE(tk_set_proj.tk5_name, tk_set.tk5_name) AS tk5Name,
               COALESCE(tk_set_proj.is_tk5_allow, tk_set.is_tk5_allow) AS tk5Allow,
               COALESCE(tk_set_proj.is_tk5_req, tk_set.is_tk5_req) AS tk5Req,
               COALESCE(tk_set_proj.tk6_name, tk_set.tk6_name) AS tk6Name,
               COALESCE(tk_set_proj.is_tk6_allow, tk_set.is_tk6_allow) AS tk6Allow,
               COALESCE(tk_set_proj.is_tk6_req, tk_set.is_tk6_req) AS tk6Req,
               COALESCE(tk_set_proj.tk7_name, tk_set.tk7_name) AS tk7Name,
               COALESCE(tk_set_proj.is_tk7_allow, tk_set.is_tk7_allow) AS tk7Allow,
               COALESCE(tk_set_proj.is_tk7_req, tk_set.is_tk7_req) AS tk7Req,
               COALESCE(tk_set_proj.tk8_name, tk_set.tk8_name) AS tk8Name,
               COALESCE(tk_set_proj.is_tk8_allow, tk_set.is_tk8_allow) AS tk8Allow,
               COALESCE(tk_set_proj.is_tk8_req, tk_set.is_tk8_req) AS tk8Req,
               COALESCE(tk_set_proj.tk9_name, tk_set.tk9_name) AS tk9Name,
               COALESCE(tk_set_proj.is_tk9_allow, tk_set.is_tk9_allow) AS tk9Allow,
               COALESCE(tk_set_proj.is_tk9_req, tk_set.is_tk9_req) AS tk9Req,
               COALESCE(tk_set_proj.tk10_name, tk_set.tk10_name) AS tk10Name,
               COALESCE(tk_set_proj.is_tk10_allow, tk_set.is_tk10_allow) AS tk10Allow,
               COALESCE(tk_set_proj.is_tk10_req, tk_set.is_tk10_req) AS tk10Req,
               emp_m.home_division AS homeDivision,
               emp_m.home_department AS homeDepartment,
               tch.updated_on AS updateDatetime,
               tch.update_count AS updateCount,
               tch.updated_by AS updateUser,
             tch.created_on AS createdOn,
             cusr.user_id AS createdId,
               CONCAT(COALESCE(addr.addr_line_1, ''), ' ',
                      COALESCE(addr.addr_line_2, ''), ' ', COALESCE(addr.city, ''),
                      ' ', COALESCE(addr.state, ''), ' ', COALESCE(addr.zip, '')) fullAddress,
               emp_type.employee_type AS employeeTypeName,
               eor_loc.corp_name AS corporationName,
               tch.is_cfwt_exempt isCfwtExempt,
               pb.is_cfwt_exempt isCfwtExemptForBatch,
               tch.is_sick_time_accrual AS isSickTimeAccrual,
               proj.is_sick_time_accrual AS isSickTimeAccrualForBatch,
                 sys.user_id AS userId,
                 tch.eor_employee_id AS eorEmployeeId,
                 pb.due_date AS dueDate,
                 tch.union_local_id AS unionLocalId,
             tch.total_gross AS totalGross,
             tch.Guarantee_Hours AS guaranteeHours,
             tch.Guarantee_Days AS guaranteeDays,
             tch.Pay_Freq AS payFrequency,
             COALESCE(ag.Agent_Name,empag.Agent_Name,'') AS agentName,
                 IIF(ag.Agent_Id IS NOT NULL, CONCAT(
                         COALESCE(ag.Addr_Line_1, ''),
                         ' ',
                         COALESCE(ag.Addr_Line_2, ''),
                         ' ',
                         COALESCE(ag.City, ''),
                         ' ',
                         COALESCE(ag.[State], ''),
                         ' ',
                         COALESCE(ag.Zip, '')
                      ),CONCAT(
                         COALESCE(empag.Addr_Line_1, ''),
                         ' ',
                         COALESCE(empag.Addr_Line_2, ''),
                         ' ',
                         COALESCE(empag.City, ''),
                         ' ',
                         COALESCE(empag.[State], ''),
                         ' ',
                         COALESCE(empag.Zip, '')
                      )) AS agentAddress,                      
             tch.Rounded_Gross AS roundedGross,
             tch.paid_gross AS paidGross,
             tch.source AS source,
			 tch.Is_Batch_Default AS isBatchDefault,
			 ISNULL(tch.estimated_gross,0.00) AS estimatedGross,
			 ISNULL(cl_emp.Client_Employee_Alternate_Id, eo_emp_cl.Client_Employee_Alternate_Id)                        AS   clientEmployeeAlternateID,
			 imprtFle.file_reference_id AS importFileReference
       FROM    CapsPay.tc_timecard_header tch WITH ( NOLOCK )
               INNER JOIN CapsPay.em_project_employee proj_emp WITH (NOLOCK) ON proj_emp.project_employee_id = tch.project_employee_id
             INNER JOIN CapsPay.em_employee cl_emp WITH (NOLOCK) ON proj_emp.employee_id = cl_emp.employee_id
               INNER JOIN CapsPay.em_occupation occ WITH (NOLOCK) ON tch.occupation_id = occ.occupation_id
               INNER JOIN CapsPay.hg_schedule_occupation sched_occ WITH (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
               INNER JOIN CapsPay.hg_schedule sched WITH (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
              LEFT JOIN CapsPay.hg_contract cont WITH (NOLOCK) ON cont.contract_id = tch.contract_id AND cont.is_active = 1
              INNER JOIN CapsPay.ax_union_local un WITH (NOLOCK) ON tch.union_local_id = un.union_local_id
              INNER JOIN CapsPay.hg_union_contract un_cont WITH (NOLOCK) ON un_cont.union_contract_id = sched.union_contract_id
               INNER JOIN CapsPay.pa_batch pb WITH (NOLOCK) ON pb.batch_id = tch.batch_id
               INNER JOIN CapsPay.cl_client cl WITH (NOLOCK) ON cl.client_id = cl_emp.client_id
               LEFT OUTER JOIN CapsPay.su_tracking_key_set tk_set WITH (NOLOCK) ON tk_set.tracking_key_set_id = cl.tracking_key_set_id
               INNER JOIN CapsPay.cl_project proj WITH (NOLOCK) ON proj_emp.project_id = proj.project_id
               LEFT OUTER JOIN CapsPay.su_tracking_key_set tk_set_proj WITH (NOLOCK) ON proj.tracking_key_set_id = tk_set_proj.tracking_key_set_id
               LEFT OUTER JOIN CapsPay.eo_eor_employee emp WITH (NOLOCK) ON cl_emp.eor_employee_id = emp.eor_employee_id
               LEFT OUTER JOIN CapsPay.eo_eor_employee_master emp_m WITH (NOLOCK) ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
               LEFT OUTER JOIN CapsPay.eo_eor_employee_address addr WITH (NOLOCK) ON emp.eor_employee_id = addr.eor_employee_id
                                                                     AND addr.addr_type = 'P'
                                                                     AND addr.is_deleted = 0
                                                      AND addr.is_latest = 1
                                                                     AND addr.effective_date = ( SELECT
                                                                     MAX(effective_date)
                                                                     FROM
                                                                     CapsPay.eo_eor_employee_address addr2
                                                                     WITH ( NOLOCK )
                                                                     WHERE
                                                                     addr2.eor_employee_id = emp.eor_employee_id
                                                                     AND addr2.addr_type = 'P'
                                                                     AND addr2.is_deleted = 0
                                                      AND addr2.is_latest = 1)
               LEFT OUTER JOIN CapsPay.aa_employee_type emp_type WITH (NOLOCK) ON emp_type.employee_type_id = emp.employee_type_id
               LEFT OUTER JOIN CapsPay.sys_security_user sys WITH (NOLOCK) ON sys.security_user_id = tch.updated_by
               LEFT OUTER JOIN CapsPay.sys_security_user cusr WITH (NOLOCK) ON cusr.security_user_id = tch.created_by
               LEFT OUTER JOIN CapsPay.eo_eor_loan_out_corp eor_loc WITH (NOLOCK) ON eor_loc.eor_loan_out_corp_id = emp.eor_loan_out_corp_id
               LEFT OUTER JOIN CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                     AND tcha.is_deleted = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = proj_emp.Agent_Id AND ag.Is_Deleted=0 AND ag.Is_Active=1 
                             AND ISNULL(proj_emp.Is_Pay_To_Agent,0)=1 
               LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = emp.Agent_Id AND empag.Is_Deleted=0 AND empag.Is_Active=1 
                            AND ISNULL(emp.Is_Pay_To_Agent,0)=1 
			   LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                                ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
								AND eo_emp_cl.client_id                   = cl_emp.client_id
                                   AND  eo_emp_cl.Is_Deleted                     = 0
			  LEFT JOIN importFileReference imprtFle ON imprtFle.Batch_Id=tch.Batch_Id
       WHERE   tch.is_deleted = 0
               AND proj_emp.is_deleted = 0
               
               AND cl_emp.is_deleted = 0
               AND tch.timecard_header_id = @P_timecardHeaderId; 

			   END;
			   GO