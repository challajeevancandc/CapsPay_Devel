SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_details]
    @P_Client_Id INT,
    @P_Project_Id INT,
    @P_Batch_Id INT,
    @P_Eor_Id TINYINT,
    @P_Eor_Employee_Id INT,
    @P_Tch_Id BIGINT,
    @P_Ssn VARCHAR(10)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        DECLARE @temp INT = 0;
        DECLARE @isGarnishmentExists BIT=0;
        IF OBJECT_ID('tempdb..#tmp_emp_details') IS NOT NULL
            DROP TABLE #tmp_emp_details;
			;with importFileReference
                    AS(
                        SELECT  fip.file_reference_id ,fip.batch_id
                        from Capspay.file_input fip 
						JOIN  capspay.Pa_Batch pb ON pb.Batch_Id = fip.Batch_Id AND pb.is_deleted=0
						where fip.batch_id = @P_Batch_Id
                        AND fip.file_type='EXCEL_IMPORTS'
                        AND fip.file_reference_id IS NOT NULL
						AND fip.is_deleted=0
						ORDER BY fip.created_on DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY 
                    ) 
      /*  SELECT @isGarnishmentExists = 1
              WHERE  EXISTS(SELECT  1
              FROM   capspay.Eo_Eor_Employee_Garnishment empgarn 
              WHERE  empgarn.Eor_Employee_Id = @P_Eor_Employee_Id
                     AND empgarn.Is_Active = 1
                     AND empgarn.Effective_Date <= GETDATE()
                     AND empgarn.Is_Deleted = 0) */
        IF @P_Eor_Employee_Id > 1
            AND ISNULL(@P_Eor_Employee_Id, 0) != 0
        /*Below query is when eor employee exists*/
        with importFileReference
                    AS(
                        SELECT  fip.file_reference_id ,fip.batch_id
                        from Capspay.file_input fip 
						JOIN  capspay.Pa_Batch pb ON pb.Batch_Id = fip.Batch_Id AND pb.is_deleted=0
						where fip.batch_id = @P_Batch_Id
                        AND fip.file_type='EXCEL_IMPORTS'
                        AND fip.file_reference_id IS NOT NULL
						AND fip.is_deleted=0
						ORDER BY fip.created_on DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY 
                    )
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
					IIF(cont.is_hide_unpaid_travel = 1 OR hs.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                    aul.union_id AS unionId,
                    hs.schedule_code AS scheduleCode,
                    em.employee_id AS employeeId,
                    epe.project_employee_id AS projectEmployeeId,
                    epe.union_contract_id AS contractUnionId,
                    epe.schedule_id AS scheduleId,
                    epe.wcomp_type_code AS wcCompcode,
                    hs.is_exempt_ind AS overtimeExempt,
                    epe.is_restrict_to_8_per_day AS restrictTo8Day,
                    epe.is_allow_pay_below_scale AS isAllowPayBelowScale,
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
                    eo.eor_employee_id AS eorEmployeeId,
                    cct.client_type AS clientType,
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
							 ISNULL(@isGarnishmentExists, 0)  AS isGarnishmentExists,
							COALESCE(em.Client_Employee_Alternate_Id,eo_emp_cl.Client_Employee_Alternate_Id,'')  AS   clientEmployeeAlternateID,
                            ifr.file_reference_id AS importFileReference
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
                    LEFT JOIN CapsPay.Cl_Client_Type cct ON cct.client_type_id = cl.client_type_id
                                                            AND cct.is_deleted = 0
                       LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = epe.Agent_Id
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(epe.Is_Pay_To_Agent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = eo.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		   AND ISNULL(eo.Is_Pay_To_Agent,0)=1 
           LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = eo.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
           LEFT JOIN importFileReference ifr ON ifr.Batch_Id = @P_Batch_Id
            WHERE   eo.is_deleted = 0
                    AND eo.eor_id = @P_Eor_Id
                    AND eo.eor_employee_id = @P_Eor_Employee_Id
            ORDER BY COALESCE(tch.start_of_week, '2000-01-01') DESC,
                    epe.updated_on DESC,
                    occ.updated_on DESC,
                    epe.project_employee_id;
        ELSE
            IF @P_Eor_Employee_Id <= 0
                OR ISNULL(@P_Eor_Employee_Id, 0) = 0
        /*Below query is when client and project employee exists and no eor employee*/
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
						IIF(cont.is_hide_unpaid_travel = 1 OR hs.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                        aul.union_id AS unionId,
                        hs.schedule_code AS scheduleCode,
                        em.employee_id AS employeeId,
                        epe.project_employee_id AS projectEmployeeId,
                        epe.union_contract_id AS contractUnionId,
                        epe.schedule_id AS scheduleId,
                        epe.wcomp_type_code AS wcCompcode,
                        hs.is_exempt_ind AS overtimeExempt,
                        epe.is_restrict_to_8_per_day AS restrictTo8Day,
                        epe.is_allow_pay_below_scale AS isAllowPayBelowScale,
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
                        COALESCE(tch.ot_premium_based_on,
                                 occ.ot_premium_based_on) AS payPremiumOtBasedOn,
                        ISNULL(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                        eo.eor_employee_id AS eorEmployeeId,
                        COALESCE(Tch.start_of_week, '2000-01-01') AS startOfWeek,
                        Epe.updated_on AS epe_updated_on,
                        Occ.updated_on AS occ_updated_on,
                        1 AS row_id,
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
							 COALESCE(em.Client_Employee_Alternate_Id,eo_emp_cl.Client_Employee_Alternate_Id,'')  AS   clientEmployeeAlternateID,
                             ifr.file_reference_id AS importFileReference
                INTO    #tmp_emp_details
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
                       LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = epe.Agent_Id
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(epe.Is_Pay_To_Agent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = eo.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		   AND ISNULL(eo.Is_Pay_To_Agent,0)=1
           LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = eo.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
           LEFT JOIN importFileReference ifr ON ifr.Batch_Id = @P_Batch_Id
                WHERE   em.is_deleted = 0
                        AND epe.is_deleted = 0
                        AND cl.is_deleted = 0
                        AND cp.is_deleted = 0
                        AND cl.eor_id = @P_Eor_Id
                        AND cl.client_id = @P_Client_Id
                        AND cp.project_id = @P_Project_Id
                        AND em.ssn = @P_Ssn
                UNION
                SELECT TOP ( 1 )
                        @P_Project_Id AS Projectid,
                        Eomaster.last_name AS Lastname,
                        Eomaster.first_name AS Firstname,
                        @P_Ssn AS Ssn,
                        CONCAT(COALESCE(Addr.addr_line_1, ''), ' ',
                               COALESCE(Addr.addr_line_2, ''), ' ',
                               COALESCE(Addr.city, ''), ' ',
                               COALESCE(Addr.state, ''), ' ',
                               COALESCE(Addr.zip, '')) AS Fulladdress,
                        Et.employee_type AS Employeetypename,
                        Eo_corp.corp_name AS Corporationname,
						0 AS isHideUnpaidTravel,
                        NULL AS Unionid,
                        '' AS Schedulecode,
                        NULL AS Employeeid,
                        NULL AS Projectemployeeid,
                        NULL AS Contractunionid,
                        NULL AS Scheduleid,
                        '' AS Wccompcode,
                        0 AS Overtimeexempt,
                        0 AS Restrictto8day,
                        0 AS IsallowPaybelowscale,
                        00 AS Payrate,
                        '' AS Rateunit,
                        '' AS Occupationcode,
                        '' AS Jobtitle,
                        00 AS Hourlypayrate,
                        00 AS Hourlyotrate,
                        00 AS Mincallhours,
                        00 AS Guaranteehours,
                        00 AS Guaranteedays,
                        00 AS Ispaypremiumot,
                        00 AS Paypremiumotbasedon,
                        0 AS Isforcepremotbased10,
                        Eo.eor_employee_id AS Eoremployeeid,
                        '2000-01-01' AS startOfWeek,
                        0 epe_updated_on,
                        0 occ_updated_on,
                        2 AS row_id,
						  ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					COALESCE(eo_emp_cl.Client_Employee_Alternate_Id,'')  AS   clientEmployeeAlternateID,
                    ifr.file_reference_id AS importFileReference
                FROM    Capspay.Eo_Eor_Employee_Master Eomaster
                        INNER JOIN Capspay.Eo_Eor_Employee Eo ON Eo.eor_employee_master_id = Eomaster.eor_employee_master_id
                                                              AND Eo.is_deleted = 0
                        LEFT JOIN Capspay.Eo_Eor_Employee_Address Addr ON Addr.eor_employee_id = Eo.eor_employee_id
                                                              AND Addr.addr_type = 'P'
                                                              AND Addr.is_latest = 1
                        LEFT JOIN Capspay.Aa_Employee_Type Et ON Et.employee_type_id = Eo.employee_type_id
                        LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp Eo_corp ON Eo_corp.eor_loan_out_corp_id = Eo.eor_loan_out_corp_id
                                                              AND Eo_corp.is_deleted = 0
                            LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = eo.Agent_Id
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 AND COALESCE(eo.Is_Pay_To_Agent,0)=1
           LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = eo.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
           LEFT JOIN importFileReference ifr ON ifr.Batch_Id = @P_Batch_Id
                WHERE   Eomaster.is_deleted = 0
                        AND Eo.is_deleted = 0
                        AND Eo.eor_id = @P_Eor_Id
                        AND Eomaster.ssn = @P_Ssn
                ORDER BY row_id,
                        startofweek DESC,
                        epe_updated_on DESC,
                        occ_updated_on DESC,
                        projectemployeeid;

	   IF OBJECT_ID('tempdb..#tmp_emp_details') IS NOT NULL
        SET @temp = ( SELECT    COUNT(*) AS tmp
                      FROM      #tmp_emp_details
                    );

        IF ISNULL(@temp, 0) <= 0
            AND ( @P_Eor_Employee_Id <= 0
                  OR ISNULL(@P_Eor_Employee_Id, 0) = 0
                )
        /*Below query is when client employee exists and no project employee and eor employee*/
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
					IIF(cont.is_hide_unpaid_travel = 1 OR hs.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                    aul.union_id AS unionId,
                    hs.schedule_code AS scheduleCode,
                    em.employee_id AS employeeId,
                    NULL AS projectEmployeeId,
                    epe.union_contract_id AS contractUnionId,
                    epe.schedule_id AS scheduleId,
                    epe.wcomp_type_code AS wcCompcode,
                    hs.is_exempt_ind AS overtimeExempt,
                    epe.is_restrict_to_8_per_day AS restrictTo8Day,
                    epe.is_allow_pay_below_scale AS isAllowPayBelowScale,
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
                    COALESCE(Tch.start_of_week, '2000-01-01') AS startOfWeek,
                    Epe.updated_on AS epe_updated_on,
                    Occ.updated_on AS occ_updated_on,
                    1 AS row_id,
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
					 COALESCE(em.Client_Employee_Alternate_Id,eo_emp_cl.Client_Employee_Alternate_Id,'')  AS   clientEmployeeAlternateID,
                     ifr.file_reference_id AS importFileReference
            FROM    Capspay.Em_Employee em
                    LEFT JOIN Capspay.Em_Project_Employee epe ON epe.employee_id = em.employee_id
                    INNER JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                    LEFT JOIN Capspay.Cl_Project cp ON cp.client_id = cl.client_id
                                                       AND cp.project_id = epe.project_id
                                                       AND epe.is_deleted = 0
                                                       AND cp.is_deleted = 0
                    LEFT JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = em.eor_employee_id
                                                            AND eo.is_deleted = 0
                                                            AND ISNULL(eo.eor_employee_id,
                                                              0) = ISNULL(NULL,
                                                              0)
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
                    LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = epe.Agent_Id
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(epe.Is_Pay_To_Agent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = eo.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		   AND ISNULL(eo.Is_Pay_To_Agent,0)=1
           LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = eo.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
           LEFT JOIN importFileReference ifr ON ifr.Batch_Id = @P_Batch_Id
            WHERE   em.is_deleted = 0
                    AND cl.is_deleted = 0
                    AND cl.eor_id = @P_Eor_Id
                    AND cl.client_id = @P_Client_Id
                    AND em.ssn = @P_Ssn;
        ELSE
            IF ISNULL(@temp, 0) > 0
                AND ( @P_Eor_Employee_Id <= 0
                      OR ISNULL(@P_Eor_Employee_Id, 0) = 0
                    )
                SELECT  *
                FROM    #tmp_emp_details;
    END;

GO 
