IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Schedule_Jobs
    WHERE Schedule_Job = 'FMS_PRINTED_CHECKS_UPLOAD'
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
    (   'FMS_PRINTED_CHECKS_UPLOAD', -- Schedule_Job - varchar(200)
        GETDATE(),                   -- Created_On - datetime
        10347,                       -- Created_By - int
        GETDATE(),                   -- Updated_On - datetime
        0,                           -- Updated_By - int
        DEFAULT                      -- Is_Deleted - bit
        );

    DECLARE @Schedule_Job_Id INT =
            (
                SELECT Schedule_Job_Id
                FROM CapsPay.Schedule_Jobs
                WHERE Schedule_Job = 'FMS_PRINTED_CHECKS_UPLOAD'
                      AND Is_Deleted = 0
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
    SELECT @Schedule_Job_Id,        -- Schedule_Job_Id - bigint
           sd.Schedule_Day_Id,      -- ScheduleDay_Id - bigint
           si.Schedule_Interval_Id, -- Schedule_Interval_Id - bigint
           1 AS Is_Enabled,         -- Is_Enabled - bit
           GETDATE() AS Created_On, -- Created_On - datetime
           10347 AS Created_By,     -- Created_By - int
           NULL,                    -- Updated_On - datetime
           NULL,                    -- Updated_By - int
           0                        -- Is_Deleted - bit
    FROM CapsPay.Schedule_Intervals si
        JOIN CapsPay.Schedule_Days sd
            ON 1 = 1
    WHERE (
              RIGHT(Schedule_Interval, 2) = '00'
              OR RIGHT(Schedule_Interval, 2) = '30'
          );
END;
ELSE
BEGIN

    SELECT 'Already Exitsts';
END;



