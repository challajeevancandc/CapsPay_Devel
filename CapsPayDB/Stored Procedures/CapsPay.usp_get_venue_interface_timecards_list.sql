SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_venue_interface_timecards_list] @P_Interface_Batch_Id BIGINT
AS
  BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT  DISTINCT
        t1.interface_timecard_id                                          AS interfaceTimecardId,
        t1.interface_batch_id                                             AS interfaceTimecardId,
        t1.work_address_1                                                 AS workAddress1,
        t1.work_city                                                      AS workCity,
        IIF(ISNULL(t1.work_state, '') = '', loc.loc_state, t1.work_state) AS workState,
        t1.work_zip                                                       AS workZip,
        t1.work_country                                                   AS workCountry,
        t1.work_start_date                                                AS workStartDate,
        COALESCE(t1.work_end_date, t1.work_start_date)                    AS workEndDate,
        t1.week_start_date                                                AS weekStartDate,
        t1.ssn                                                            AS ssn,
        t1.work_department                                                AS workDepartment,
        t1.work_division                                                  AS workDivision,
        t1.project_gl                                                     AS projectGl,
        t1.job_gl                                                         AS jobGl,
        t1.union_code                                                     AS unionCode,
        t1.earnings_code                                                  AS earningsCode,
        RTRIM(LTRIM(t1.performance_type))                                 AS performanceType,
        t1.contract_name                                                  AS contractName,
        t1.contract_id                                                    AS contractId,
        t1.worker_comp_type                                               AS workerCompType,
        t1.paid_rate                                                      AS paidRate,
        t1.scale_rate                                                     AS scaleRate,
        t1.cost_code                                                      AS costCode,
        t1.pay_period                                                     AS payPeriod,
        t1.work_units                                                     AS workUnits,
        t1.time_in                                                        AS timeIn,
        t1.meal1_out                                                      AS meal1Out,
        t1.meal1_in                                                       AS meal1In,
        t1.meal2_out                                                      AS meal2Out,
        t1.meal2_in                                                       AS meal2In,
        t1.time_out                                                       AS timeOut,
        t1.num_100_hrs                                                    AS num100Hrs,
        t1.num_150_hrs                                                    AS num150Hrs,
        t1.num_200_hrs                                                    AS num200Hrs,
        t1.num_oth_hrs                                                    AS numOthHrs,
        t1.oth_multiplier                                                 AS othMultiplier,
        t1.per_diem_amount                                                AS perDiemAmount,
        t1.misc_amount                                                    AS miscAmount,
        t1.status                                                         AS status,
        t1.msg                                                            AS msg,
        hgso.schedule_occupation_id                                       AS contractUnionScheduleOccupationId,
        hgso.schedule_id                                                  AS contractUnionScheduleId,
        uc.union_contract_id                                              AS contractUnionId,
        ul.union_local_id                                                 AS unionLocalId,
        hgso.description                                                  AS occupationDescription,
        t1.client_prod_job_num                                            AS clientProdJobNumberId,
        t1.project_location_id                                            AS projectLocationId,
        t1.location_id                                                    AS locationId,
        t1.updated_by                                                     AS updateUser,
        IIF(ISNULL(loc.loc_code, '') = 'HS', 'HS - HS', '')               AS locationCode,
        ISNULL(s.timecard_type_id, 0)                                     AS timecardTypeId,
        ul.union_id                                                       AS unionId
FROM
        Capspay.Vi_Interface_Timecard  t1 WITH (NOLOCK)
    LEFT JOIN
        CapsPay.Su_Location            loc
            ON loc.location_id = t1.location_id
               AND loc.is_deleted = 0
    INNER JOIN
        Capspay.Ax_Union_Local         ul WITH (NOLOCK)
            ON ul.union_id = RTRIM(LTRIM(t1.union_code))
               AND ul.is_deleted = 0
    INNER JOIN
        Capspay.Hg_Union_Contract      uc WITH (NOLOCK)
            ON uc.contract_id = t1.contract_id
               AND uc.union_local_id = ul.union_local_id
               AND uc.is_deleted = 0
    INNER JOIN
        Capspay.Hg_Schedule            s WITH (NOLOCK)
            ON uc.union_contract_id = s.union_contract_id
               AND s.is_deleted = 0
    INNER JOIN
        Capspay.Hg_Schedule_Occupation hgso WITH (NOLOCK)
            ON hgso.schedule_id = s.schedule_id
               AND hgso.is_deleted = 0
               AND hgso.occ_code = t1.performance_type
               AND hgso.is_active = 1
WHERE
        t1.is_deleted = 0
        AND t1.interface_batch_id = @P_Interface_Batch_Id
ORDER BY
        t1.ssn,
        t1.work_start_date,
        t1.work_division;
END;
GO