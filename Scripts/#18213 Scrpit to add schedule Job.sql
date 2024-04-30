





SELECT * FROM CapsPay.Sys_Security_User WHERE Email LIKE '%jeevan%'



SELECT * FROM CapsPay.Schedule_Intervals WHERE Schedule_Interval LIKE '%00'


IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Schedule_Jobs
        WHERE
            Schedule_Job   = 'Create_Or_Update_FMS_Org'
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
                'Create_Or_Update_FMS_Org',  -- Schedule_Job - varchar(200)
                GETDATE(),                                          -- Created_On - datetime
                10347,                                              -- Created_By - int
                NULL,                                               -- Updated_On - datetime
                NULL,                                               -- Updated_By - int
                0                                                   -- Is_Deleted - bit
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
                            sj.Schedule_Job_Id,
                            sd.Schedule_Day_Id,
                            si.Schedule_Interval_Id,
                            1      AS Is_Enabled,
                            GETDATE(),
                            10347,
                            NULL,
                            NULL,
                            0
                    FROM
                            CapsPay.Schedule_Intervals si
                        JOIN
                            CapsPay.Schedule_Jobs      sj
                                ON 1 = 1
                        JOIN
                            CapsPay.Schedule_Days      sd
                                ON 1 = 1
                    WHERE
                            sj.Schedule_Job = 'Create_Or_Update_FMS_Org'
                            AND si.Schedule_Interval LIKE '%00';
    END;
ELSE
    BEGIN
        SELECT
            'Already EXists';
    END;


