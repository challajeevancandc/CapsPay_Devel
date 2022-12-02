IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Schedule_Jobs
        WHERE
            Schedule_Job   = 'FR_Follow_Up'
            AND Is_Deleted = 0
    )
    BEGIN
        INSERT INTO CapsPay.Schedule_Jobs
            (
                Schedule_Job,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Is_Deleted
            )
        VALUES
            (
                'FR_Follow_Up', -- Schedule_Job - varchar(200)
                GETDATE(),      -- Created_On - datetime
                10347,          -- Created_By - int
                NULL,           -- Updated_On - datetime
                NULL,           -- Updated_By - int
                0               -- Is_Deleted - bit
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
                                    Schedule_Job   = 'FR_Follow_Up'
                                    AND Is_Deleted = 0
                            ),                          -- Schedule_Job_Id - bigint
                            inm.ScheduleDay_Id,         -- ScheduleDay_Id - bigint
                            inm.Schedule_Interval_Id,   -- Schedule_Interval_Id - bigint
                            0,                          -- Is_Enabled - bit
                            GETDATE(),                  -- Created_On - datetime
                            10347,                      -- Created_By - int
                            NULL,                       -- Updated_On - datetime
                            NULL,                       -- Updated_By - int
                            0                           -- Is_Deleted - bit
                    FROM
                            CapsPay.Schedule_Interval_Mapping inm
                        JOIN
                            CapsPay.Schedule_Jobs             sj
                                ON sj.Schedule_Job_Id = inm.Schedule_Job_Id
                    WHERE
                            sj.Schedule_Job = 'FMS_Checkstub_Upload';

        UPDATE
                inm
        SET
                inm.Is_Enabled = 1
        FROM
                CapsPay.Schedule_Interval_Mapping inm
            JOIN
                CapsPay.Schedule_Jobs             sj
                    ON sj.Schedule_Job_Id          = inm.Schedule_Job_Id
            JOIN
                CapsPay.Schedule_Intervals        interv
                    ON interv.Schedule_Interval_Id = inm.Schedule_Interval_Id
        WHERE
                sj.Schedule_Job                        = 'FR_Follow_Up'
                AND RIGHT(interv.Schedule_Interval, 2) != '30';
    END;



