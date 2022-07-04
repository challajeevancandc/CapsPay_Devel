INSERT INTO [CapsPay].[Schedule_Interval_Mapping]
        ( [Schedule_Job_Id] ,
          [ScheduleDay_Id] ,
          [Schedule_Interval_Id] ,
          [Is_Enabled] ,
          [Created_On] ,
          [Created_By] ,
          [Updated_On] ,
          [Updated_By] ,
          [Is_Deleted]
        )

SELECT DISTINCT j.Schedule_Job_Id,d.Schedule_Day_Id,i.Schedule_Interval_Id,1,GETDATE(),10347,GETDATE(),10347,0
FROM CapsPay.Schedule_Days d
JOIN CapsPay.Schedule_Jobs j ON 1=1
JOIN CapsPay.Schedule_Intervals i ON 1=1
WHERE j.Schedule_Job='Auto_Timecard_Creation'





