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
(  'Auto_Timecard_Creation',   -- Schedule_Job - varchar(200)
    GETDATE(),   -- Created_On - datetime
    10347,   -- Created_By - int
    GETDATE(),   -- Updated_On - datetime
    10347,   -- Updated_By - int
    0 -- Is_Deleted - bit
    )