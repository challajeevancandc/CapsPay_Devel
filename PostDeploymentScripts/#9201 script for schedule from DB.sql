IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Schedule_Jobs
               WHERE  Schedule_Job = 'FMS_Invoice_Upload' and is_deleted=0)
BEGIN

INSERT INTO CapsPay.Schedule_Jobs
        ( Schedule_Job ,
          Created_On ,
          Created_By ,
		  Updated_On,
		  Updated_By,
          Is_Deleted
        )
VALUES  ( 'FMS_Invoice_Upload' , -- Schedule - varchar(50)
          GETDATE() , -- Created_On - datetime
          27169 , -- Created_By - int
          GETDATE() , -- Updated_On - datetime
          27169 , -- Updated_By - int
          0  -- Is_Deleted - bit
        )
		
--------------------------------------------------------------------------------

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

SELECT DISTINCT j.Schedule_Job_Id,d.Schedule_Day_Id,i.Schedule_Interval_Id,1,GETDATE(),27169,GETDATE(),27169,0
FROM CapsPay.Schedule_Days d
JOIN CapsPay.Schedule_Jobs j ON 1=1
JOIN CapsPay.Schedule_Intervals i ON 1=1 WHERE j.Schedule_Job_Id=(SELECT Schedule_Job_Id 
FROM CapsPay.Schedule_Jobs WHERE Schedule_Job='FMS_Invoice_Upload')
END;
