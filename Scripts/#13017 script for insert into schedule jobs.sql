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
ON schedjob.Schedule_Job_Id = schedintervmap.Schedule_Job_Id where Schedule_Job='FMS_Checkstub_Upload' AND Is_Enabled=1 
 
 
 