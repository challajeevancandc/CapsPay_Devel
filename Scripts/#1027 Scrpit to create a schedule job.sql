 IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Schedule_Jobs
        WHERE
            Schedule_Job   = 'Excel_Import_Exception_Report'
            AND Is_Deleted = 0
    )
    BEGIN
 INSERT INTO capspay.Schedule_Jobs
 (
     Schedule_Job,
     Created_On,
     Created_By,
     Updated_On,
     Updated_By,
     Is_Deleted
 )
 VALUES
 (   'Excel_Import_Exception_Report', 
     GETDATE(),  
     10347,  
     NULL,  
     NULL,  
     0 
     );

     INSERT INTO CapsPay.Schedule_Interval_Mapping
            (
                Schedule_Job_Id,
                ScheduleDay_Id,
                Schedule_Interval_Id,
                Is_Enabled,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Is_Deleted
            )
                SELECT
                            (
                                SELECT
                                    Schedule_Job_Id
                                FROM
                                    CapsPay.Schedule_Jobs
                                WHERE
                                    Schedule_Job   = 'Excel_Import_Exception_Report'
                                    AND Is_Deleted = 0
                            ) as ScheduleJobId,                          -- Schedule_Job_Id - bigint
                            sd.schedule_day_id as scheduleDayId,         -- ScheduleDay_Id - bigint
                            (select si.Schedule_Interval_Id from CapsPay.Schedule_Intervals si where Schedule_Interval='06:00') as ScheduleIntervalId,   -- Schedule_Interval_Id - bigint
                            1 as IsEnabled,                          -- Is_Enabled - bit
                            GETDATE() as CreatedOn,                  -- Created_On - datetime
                            10347 as CreatedBy,                      -- Created_By - int
                            NULL as UpdatedOn,                       -- Updated_On - datetime
                            NULL as UpdatedBy,                       -- Updated_By - int
                            0   as IsDeleted                        -- Is_Deleted - bit
                    FROM
                            CapsPay.Schedule_Days sd where sd.schedule_day_id not in (1,7);
    END;

