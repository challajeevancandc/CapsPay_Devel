SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_contract_with_hire_location_list] @P_Client_Id              INT,
                                                                          @P_Project_Id             INT,
                                                                          @P_Union_Local_Id         INT,
                                                                          @P_Location_Id            SMALLINT,
                                                                          @P_Project_Location_Id    SMALLINT,
                                                                          @P_Schedule_Occupation_Id INT,
                                                                          @P_Contract_Type_Id       SMALLINT,
                                                                          @P_Hire_Location_Id       SMALLINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Client_Id IS NULL
              OR @P_Project_Id IS NULL
              OR @P_Union_Local_Id IS NULL
              OR @P_Location_Id IS NULL
              OR @P_Project_Location_Id IS NULL
              OR @P_Schedule_Occupation_Id IS NULL
              OR @P_Contract_Type_Id IS NULL
              OR @P_Hire_Location_Id IS NULL
            RETURN
              SELECT          cont.contract_id,
                              sched.schedule_id,
                              cont.contract_name AS contractName,
                              cont.is_hire_locations_not_required AS doesNotRequireHireLocations,
                              cont.is_half_day_allowed AS isHalfDayAllowed,
                              un.is_non_union AS nonUnion,
                              sched.is_disallow_pay_hourly AS disallowPayHourly,
                              sched.is_disallow_pay_daily AS disallowPayDaily,
                              sched.is_disallow_pay_weekly AS disallowPayWeekly,
                              sched.is_disallow_hourly_guarantee AS disallowHourlyGuarantee
              FROM            Capspay.Ax_Union_Local un
              INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_cont.union_local_id = un.union_local_id
                                                                   AND un_cont.is_deleted = 0
              INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                                          AND cont.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule sched ON un_cont.union_contract_id = sched.union_contract_id
                                                           AND sched.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched.schedule_id = sched_occ.schedule_id
                                                                          AND sched_occ.is_active = 1
                                                                          AND sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Contract_Work_Location cont_wloc ON cont_wloc.contract_id = cont.contract_id
                                                                             AND cont_wloc.is_deleted = 0
              INNER JOIN      Capspay.Hg_Contract_Hire_Location cont_hloc ON cont_hloc.contract_id = cont.contract_id
                                                                             AND cont_hloc.is_deleted = 0
              INNER JOIN      Capspay.Su_Hire_Location hloc ON cont_hloc.hire_location_id = hloc.hire_location_id
                                                               AND hloc.is_deleted = 0
              LEFT OUTER JOIN Capspay.Cl_Client_Contract cl_cont ON cl_cont.contract_id = cont.contract_id
                                                                    AND cl_cont.is_deleted = 0
                                                                    AND cl_cont.client_id = @P_Client_Id
              LEFT OUTER JOIN Capspay.Cl_Project_Contract proj_cont ON proj_cont.contract_id = cont.contract_id
                                                                       AND proj_cont.is_deleted = 0
                                                                       AND proj_cont.project_id = @P_Project_Id
              WHERE           un.union_id = @P_Union_Local_Id
                              AND cont_wloc.location_id = @P_Location_Id
                              AND sched_occ.schedule_occupation_id = @P_Schedule_Occupation_Id
                              AND cont_hloc.hire_location_id = @P_Hire_Location_Id
                              AND cont.contract_type_id = @P_Contract_Type_Id
                              AND un.is_deleted = 0
                              AND (cl_cont.contract_id IS NOT NULL
                                    OR proj_cont.contract_id IS NOT NULL)
              GROUP           BY
                cont.contract_id,
                sched.schedule_id,
                cont.contract_name,
                cont.is_hire_locations_not_required,
                cont.is_half_day_allowed,
                un.is_non_union,
                sched.is_disallow_pay_hourly,
                sched.is_disallow_pay_daily,
                sched.is_disallow_pay_weekly,
                sched.is_disallow_hourly_guarantee
              ORDER           BY
                cont.contract_id,
                sched.schedule_id,
                cont.contract_name
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
