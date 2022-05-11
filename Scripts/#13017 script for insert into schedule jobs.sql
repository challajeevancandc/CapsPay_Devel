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
(  'Auto_Send_Invoice_Report_Mail',   -- Schedule_Job - varchar(200)
    GETDATE(),   -- Created_On - datetime
    10347,   -- Created_By - int
    GETDATE(),   -- Updated_On - datetime
    10347,   -- Updated_By - int
    0 -- Is_Deleted - bit
    )

	INSERT INTO CapsPay.Schedule_Interval_Mapping
	   ( Schedule_Job_Id,
	    ScheduleDay_Id,
	    Schedule_Interval_Id,
	    Is_Enabled,
	    Created_On,
	    Created_By,
	    Updated_On,
	    Updated_By,
	    Is_Deleted)
SELECT (SELECT Schedule_Job_Id FROM CapsPay.Schedule_Jobs WHERE Schedule_Job='Auto_Send_Invoice_Report_Mail'),    -- Schedule_Job_Id - bigint
	    ScheduleDay_Id,    -- ScheduleDay_Id - bigint
	    Schedule_Interval_Id,    -- Schedule_Interval_Id - bigint
	    Is_Enabled, -- Is_Enabled - bit
	    GETDATE(),    -- Created_On - datetime
	    10347,    -- Created_By - int
	    GETDATE(),    -- Updated_On - datetime
	    17,    -- Updated_By - int
	  schedjob.  Is_Deleted  -- Is_Deleted - bit
 FROM CapsPay.Schedule_Interval_Mapping AS schedintervmap JOIN CapsPay.Schedule_Jobs AS schedjob
ON schedjob.Schedule_Job_Id = schedintervmap.Schedule_Job_Id where Schedule_Job='FMS_Checkstub_Upload' 
 
 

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


SELECT * FROM CapsPay.Schedule_Interval_Mapping WHERE ScheduleDay_Id=4 AND Is_Enabled=1

DECLARE @interv TIME='00:00:00.0000000'

--PRINT CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm'))
SET @interv = DATEADD(MINUTE,5,@interv)
WHILE(CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm'))!='00:00')
BEGIN
PRINT CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm'))
INSERT INTO CapsPay.Schedule_Intervals
(
    Schedule_Interval,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By,
    Is_Deleted
)
SELECT DISTINCT CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm')),   -- Schedule_Interval - varchar(50)
    GETDATE(),   -- Created_On - datetime
    10347,   -- Created_By - int
    GETDATE(),   -- Updated_On - datetime
    10347,   -- Updated_By - int
    0 -- Is_Deleted - bit
 WHERE NOT EXISTS
 (SELECT 1 FROM CapsPay.Schedule_Intervals AS schedinterv
 WHERE schedinterv.Schedule_Interval=CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm')))
SET @interv = DATEADD(MINUTE,5,@interv)
END

----------------------------------------additional script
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
SELECT DISTINCT 5 AS Schedule_Job_Id,
    im.ScheduleDay_Id AS ScheduleDay_Id,
    interv.Schedule_Interval_Id,
    1 AS Is_Enabled,
    GETDATE() AS Created_On,
    10347 AS Created_By,
    GETDATE() AS Updated_On,
    10347 AS Updated_By,
    0 AS Is_Deleted
FROM CapsPay.Schedule_Intervals interv
JOIN CapsPay.Schedule_Interval_Mapping im ON 1=1 
WHERE (RIGHT(interv.Schedule_Interval,2)=15 OR RIGHT(interv.Schedule_Interval,2)=45)
AND im.Schedule_Job_Id=5

UPDATE CapsPay.Schedule_Interval_Mapping SET Is_Enabled=0 WHERE Schedule_Job_Id=5

--SELECT DISTINCT interv.Schedule_Interval
UPDATE im SET Is_Enabled=1 
FROM CapsPay.Schedule_Interval_Mapping im
JOIN CapsPay.Schedule_Intervals interv ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id
WHERE im.Schedule_Job_Id=5 AND (RIGHT(interv.Schedule_Interval,2)=15 OR RIGHT(interv.Schedule_Interval,2)=45)
AND interv.Schedule_Interval!='00:15'



