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
SELECT DISTINCT 
 2 AS Schedule_Job_Id,
    im.ScheduleDay_Id AS ScheduleDay_Id,
    interv.Schedule_Interval_Id,
    1 AS Is_Enabled,
    GETDATE() AS Created_On,
    10347 AS Created_By,
    GETDATE() AS Updated_On,
    10347 AS Updated_By,
    0 AS Is_Deleted
FROM CapsPay.Schedule_Interval_Mapping im 
JOIN CapsPay.Schedule_Intervals interv ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id
WHERE (RIGHT(interv.Schedule_Interval,2)=15 OR  
 RIGHT(interv.Schedule_Interval,2)=45 ) AND im.Schedule_Job_Id=5
AND  NOT EXISTS (SELECT 1 FROM CapsPay.Schedule_Interval_Mapping imv 
WHERE im.Schedule_Interval_Id=imv.Schedule_Interval_Id
AND imv.Schedule_Job_Id=im.Schedule_Job_Id AND im.ScheduleDay_Id=imv.ScheduleDay_Id
AND imv.Schedule_Job_Id=2)


UPDATE CapsPay.Schedule_Interval_Mapping SET Is_Enabled=1 WHERE Schedule_Job_Id=2 AND Is_Enabled=0
