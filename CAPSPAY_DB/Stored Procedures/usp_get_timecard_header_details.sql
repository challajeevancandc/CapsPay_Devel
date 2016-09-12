SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_details]
    @P_Client_Id INT,
    @P_Project_Id INT,
    @P_Eor_Id TINYINT,
    @P_Eor_Employee_Id INT,
    @P_Tch_Id BIGINT,
    @P_Ssn VARCHAR(10)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        IF @P_Eor_Employee_Id <= 0
            OR @P_Eor_Employee_Id = NULL
            SELECT TOP ( 1 )
                    @P_Project_Id AS projectId,
                    ISNULL(eomaster.last_name, em.last_name) AS lastName,
                    ISNULL(eomaster.first_name, em.first_name) AS firstName,
                    @P_Ssn AS ssn,
                    CONCAT(COALESCE(addr.addr_line_1, ''), ' ',
                           COALESCE(addr.addr_line_2, ''), ' ',
                           COALESCE(addr.city, ''), ' ',
                           COALESCE(addr.state, ''), ' ',
                           COALESCE(addr.zip, '')) AS fullAddress,
                    et.employee_type AS employeeTypeName,
                    eo_corp.corp_name AS corporationName,
                    aul.union_id AS unionId,
                    hs.schedule_code AS scheduleCode,
                    em.employee_id AS employeeId,
                    epe.project_employee_id AS projectEmployeeId,
                    epe.union_contract_id AS contractUnionId,
                    epe.schedule_id AS scheduleId,
                    epe.wcomp_type_code AS wcCompcode,
                    hs.is_exempt_ind AS overtimeExempt,
                    epe.is_restrict_to_8_per_day AS restrictTo8Day,
                    epe.is_allow_pay_below_scale AS isAllowBelowScaleRate,
                    COALESCE(tch.pay_rate, occ.pay_rate) AS payRate,
                    COALESCE(tch.rate_units, occ.rate_units) AS rateUnit,
                    COALESCE(tch_sch.occ_code, hso.occ_code) AS occupationCode,
                    COALESCE(tch_sch.description, hso.description) AS jobTitle,
                    COALESCE(tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
                    COALESCE(tch.hourly_ot_rate, occ.hourly_ot_rate) AS hourlyOtRate,
                    COALESCE(tch.min_call_hrs, occ.min_call_hrs) AS minCallHours,
                    COALESCE(tch.guarantee_hours, occ.guarantee_hours) AS guaranteeHours,
                    COALESCE(tch.guarantee_days, occ.guarantee_days) AS guaranteeDays,
                    COALESCE(tch.is_pay_premium_ot, occ.is_pay_premium_ot) AS isPayPremiumOt,
                    COALESCE(tch.ot_premium_based_on, occ.ot_premium_based_on) AS payPremiumOtBasedOn,
                    ISNULL(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
					eo.eor_employee_id AS eorEmployeeId,
					COALESCE(Tch.Start_of_week, '2000-01-01') AS startOfWeek,
					Epe.Updated_on AS epe_updated_on,
                    Occ.Updated_on AS occ_updated_on,
					1 AS row_id
            FROM    Capspay.Em_Employee em
                    INNER JOIN Capspay.Em_Project_Employee epe ON epe.employee_id = em.employee_id
                    INNER JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                    INNER JOIN Capspay.Cl_Project cp ON cp.client_id = cl.client_id
                                                        AND cp.project_id = epe.project_id
                    LEFT JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = em.eor_employee_id
                                                            AND eo.is_deleted = 0
                                                            AND eo.eor_employee_id = @P_Eor_Employee_Id
                    LEFT JOIN Capspay.Eo_Eor_Employee_Master eomaster ON eomaster.eor_employee_master_id = eo.eor_employee_master_id
                                                              AND eomaster.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Union_Contract huc ON huc.union_contract_id = epe.union_contract_id
                                                              AND huc.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Contract cont ON cont.contract_id = huc.contract_id
                                                          AND cont.is_deleted = 0
                    LEFT JOIN Capspay.Ax_Union_Local aul ON aul.union_local_id = huc.union_local_id
                                                            AND aul.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Schedule hs ON hs.schedule_id = epe.schedule_id
                    LEFT JOIN Capspay.Em_Occupation occ ON occ.project_employee_id = epe.project_employee_id
                    LEFT JOIN Capspay.Pa_Batch pb ON pb.project_id = cp.project_id
                                                     AND pb.is_deleted = 0
                    LEFT JOIN Capspay.Tc_Timecard_Header tch ON tch.occupation_id = occ.occupation_id
                                                              AND tch.batch_id = pb.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND tch.timecard_header_id = @P_Tch_Id
                    LEFT JOIN Capspay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = occ.schedule_occupation_id
                                                              AND hso.is_deleted = 0
                    LEFT JOIN Capspay.Em_Occupation tc_occ ON tc_occ.occupation_id = tch.occupation_id
                                                              AND tc_occ.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Schedule_Occupation tch_sch ON tch_sch.schedule_occupation_id = tc_occ.schedule_occupation_id
                                                              AND tch_sch.is_deleted = 0
                    LEFT JOIN Capspay.Eo_Eor_Employee_Address addr ON addr.eor_employee_id = eo.eor_employee_id
                                                              AND addr.addr_type = 'P'
                                                              AND addr.is_latest = 1
                    LEFT JOIN Capspay.Aa_Employee_Type et ON et.employee_type_id = eo.employee_type_id
                    LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp eo_corp ON eo_corp.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                              AND eo_corp.is_deleted = 0
            WHERE   em.is_deleted = 0
                    AND epe.is_deleted = 0
                    AND cl.is_deleted = 0
                    AND cp.is_deleted = 0
                    AND cl.eor_id = @P_Eor_Id
                    AND cl.client_id = @P_Client_Id
                    AND cp.project_id = @P_Project_Id
                    AND em.ssn = @P_Ssn

		  UNION
			 SELECT TOP(1)
                    @P_Project_Id AS Projectid,
                    Eomaster.Last_name AS Lastname,
                    Eomaster.First_name AS Firstname,
                    @P_Ssn AS Ssn,
                    Concat(COALESCE(Addr.Addr_line_1, ''), ' ',
                           COALESCE(Addr.Addr_line_2, ''), ' ',
                           COALESCE(Addr.City, ''), ' ',
                           COALESCE(Addr.State, ''), ' ',
                           COALESCE(Addr.Zip, '')) AS Fulladdress,
                    Et.Employee_type AS Employeetypename,
                    Eo_corp.Corp_name AS Corporationname,
                    NULL AS Unionid,
                    '' AS Schedulecode,
                    NULL AS Employeeid,
                    NULL AS Projectemployeeid,
                    NULL AS Contractunionid,
                    NULL AS Scheduleid,
                    '' AS Wccompcode,
                    0 AS Overtimeexempt,
                    0 AS Restrictto8day,
                    0 AS Isallowbelowscalerate,
                    00 AS Payrate,
                    '' AS Rateunit,
                    '' AS Occupationcode,
                    ''  AS Jobtitle,
                    00  AS Hourlypayrate,
                    00  AS Hourlyotrate,
                    00  AS Mincallhours,
                    00 AS Guaranteehours,
                    00 AS Guaranteedays,
                    00 AS Ispaypremiumot,
                    00 AS Paypremiumotbasedon,
                    0 AS Isforcepremotbased10,
					Eo.Eor_employee_id AS Eoremployeeid,
					'2000-01-01'AS startOfWeek,
					0 epe_updated_on,
                    0 occ_updated_on,
					2 AS row_id
            FROM    Capspay.Eo_eor_employee_master Eomaster
                    INNER JOIN Capspay.Eo_eor_employee Eo ON Eo.Eor_employee_master_id = Eomaster.Eor_employee_master_id
                                                            AND Eo.Is_deleted = 0
                    LEFT JOIN Capspay.Eo_eor_employee_address Addr ON Addr.Eor_employee_id = Eo.Eor_employee_id
                                                              AND Addr.Addr_type = 'P'
                                                              AND Addr.Is_latest = 1
                    LEFT JOIN Capspay.Aa_employee_type Et ON Et.Employee_type_id = Eo.Employee_type_id
                    LEFT JOIN Capspay.Eo_eor_loan_out_corp Eo_corp ON Eo_corp.Eor_loan_out_corp_id = Eo.Eor_loan_out_corp_id
                                                              AND Eo_corp.Is_deleted = 0
            WHERE   Eomaster.Is_deleted = 0
                    AND Eo.Is_deleted = 0
				AND Eo.Eor_id = @P_Eor_Id
                    AND Eomaster.Ssn = @P_Ssn          
		  
		  ORDER BY row_id, startOfWeek DESC,
                    epe_updated_on DESC,
                    occ_updated_on DESC,
                    Projectemployeeid;
        ELSE
            SELECT TOP ( 1 )
                    @P_Project_Id AS projectId,
                    ISNULL(eomaster.last_name, em.last_name) AS lastName,
                    ISNULL(eomaster.first_name, em.first_name) AS firstName,
                    @P_Ssn AS ssn,
                    CONCAT(COALESCE(addr.addr_line_1, ''), ' ',
                           COALESCE(addr.addr_line_2, ''), ' ',
                           COALESCE(addr.city, ''), ' ',
                           COALESCE(addr.state, ''), ' ',
                           COALESCE(addr.zip, '')) AS fullAddress,
                    et.employee_type AS employeeTypeName,
                    eo_corp.corp_name AS corporationName,
                    aul.union_id AS unionId,
                    hs.schedule_code AS scheduleCode,
                    em.employee_id AS employeeId,
                    epe.project_employee_id AS projectEmployeeId,
                    epe.union_contract_id AS contractUnionId,
                    epe.schedule_id AS scheduleId,
                    epe.wcomp_type_code AS wcCompcode,
                    hs.is_exempt_ind AS overtimeExempt,
                    epe.is_restrict_to_8_per_day AS restrictTo8Day,
                    epe.is_allow_pay_below_scale AS isAllowBelowScaleRate,
                    COALESCE(tch.pay_rate, occ.pay_rate) AS payRate,
                    COALESCE(tch.rate_units, occ.rate_units) AS rateUnit,
                    COALESCE(tch_sch.occ_code, hso.occ_code) AS occupationCode,
                    COALESCE(tch_sch.description, hso.description) AS jobTitle,
                    COALESCE(tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
                    COALESCE(tch.hourly_ot_rate, occ.hourly_ot_rate) AS hourlyOtRate,
                    COALESCE(tch.min_call_hrs, occ.min_call_hrs) AS minCallHours,
                    COALESCE(tch.guarantee_hours, occ.guarantee_hours) AS guaranteeHours,
                    COALESCE(tch.guarantee_days, occ.guarantee_days) AS guaranteeDays,
                    COALESCE(tch.is_pay_premium_ot, occ.is_pay_premium_ot) AS isPayPremiumOt,
                    COALESCE(tch.ot_premium_based_on, occ.ot_premium_based_on) AS payPremiumOtBasedOn,
                    ISNULL(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                    ISNULL(aul.is_allow_ot_premium, 0) AS isAllowPremiumOT,
				eo.Eor_Employee_Id AS eorEmployeeId,
				cct.Client_Type AS clientType
            FROM    Capspay.Eo_Eor_Employee eo
                    INNER JOIN Capspay.Eo_Eor_Employee_Master eomaster ON eomaster.eor_employee_master_id = eo.eor_employee_master_id
                                                              AND eomaster.is_deleted = 0
                    LEFT JOIN Capspay.Em_Employee em ON eo.eor_employee_id = em.eor_employee_id
                                                        AND em.is_deleted = 0
                                                        AND em.client_id = @P_Client_Id
                    LEFT JOIN Capspay.Em_Project_Employee epe ON epe.employee_id = em.employee_id
                                                              AND epe.is_deleted = 0
                                                              AND epe.project_id = @P_Project_Id
                    LEFT JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                                                      AND cl.is_deleted = 0
                                                      AND cl.client_id = @P_Client_Id
                    LEFT JOIN Capspay.Cl_Project cp ON cp.client_id = cl.client_id
                                                       AND cp.project_id = epe.project_id
                                                       AND cp.is_deleted = 0
                                                       AND cp.project_id = @P_Project_Id
                    LEFT JOIN Capspay.Hg_Union_Contract huc ON huc.union_contract_id = epe.union_contract_id
                                                              AND huc.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Contract cont ON cont.contract_id = huc.contract_id
                                                          AND cont.is_deleted = 0
                    LEFT JOIN Capspay.Ax_Union_Local aul ON aul.union_local_id = huc.union_local_id
                                                            AND aul.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Schedule hs ON hs.schedule_id = epe.schedule_id
                    LEFT JOIN Capspay.Em_Occupation occ ON occ.project_employee_id = epe.project_employee_id
                    LEFT JOIN Capspay.Pa_Batch pb ON pb.project_id = cp.project_id
                                                     AND pb.is_deleted = 0
                    LEFT JOIN Capspay.Tc_Timecard_Header tch ON tch.occupation_id = occ.occupation_id
                                                              AND tch.batch_id = pb.batch_id
                                                              AND tch.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = occ.schedule_occupation_id
                                                              AND hso.is_deleted = 0
                    LEFT JOIN Capspay.Em_Occupation tc_occ ON tc_occ.occupation_id = tch.occupation_id
                                                              AND tc_occ.is_deleted = 0
                    LEFT JOIN Capspay.Hg_Schedule_Occupation tch_sch ON tch_sch.schedule_occupation_id = tc_occ.schedule_occupation_id
                                                              AND tch_sch.is_deleted = 0
                    LEFT JOIN Capspay.Eo_Eor_Employee_Address addr ON addr.eor_employee_id = eo.eor_employee_id
                                                              AND addr.addr_type = 'P'
                                                              AND addr.is_latest = 1
                    LEFT JOIN Capspay.Aa_Employee_Type et ON et.employee_type_id = eo.employee_type_id
                    LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp eo_corp ON eo_corp.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                              AND eo_corp.is_deleted = 0
				LEFT JOIN CapsPay.Cl_Client_Type cct ON cct.Client_Type_Id = cl.Client_Type_Id AND cct.Is_Deleted = 0
            WHERE   eo.is_deleted = 0
                    AND eo.eor_id = @P_Eor_Id
                    AND eo.eor_employee_id = @P_Eor_Employee_Id
            ORDER BY COALESCE(tch.start_of_week, '2000-01-01') DESC,
                    epe.updated_on DESC,
                    occ.updated_on DESC,
                    epe.project_employee_id;
    END

GO	
