IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Schedule_Jobs
    WHERE Schedule_Job = 'Review_Files_Upload'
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
    (   'Review_Files_Upload', -- Schedule - varchar(50)
        GETDATE(),             -- Created_On - datetime
        10347,                 -- Created_By - int
        GETDATE(),             -- Updated_On - datetime
        10347,                 -- Updated_By - int
        0                      -- Is_Deleted - bit
        );
END;

-------------------------------------------------------------------------------------------------------------------------------------------------------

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
SELECT sjob.Schedule_Job_Id,
       ScheduleDay_Id,
       Schedule_Interval_Id,
       1 AS  Is_Enabled,
       GETDATE(),
       10347,
       NULL,
       NULL,
       0
FROM CapsPay.Schedule_Interval_Mapping im
 LEFT JOIN CapsPay.Schedule_Jobs  sjob ON 
 sjob.Schedule_Job='Review_Files_Upload' AND sjob.Is_Deleted=0
WHERE im.ScheduleDay_Id IN (2,3,4,5,6) AND 
im.Schedule_Job_Id =
(
    SELECT Schedule_Job_Id
    FROM CapsPay.Schedule_Jobs
    WHERE Schedule_Job = 'Auto_Timecard_Creation'
);

