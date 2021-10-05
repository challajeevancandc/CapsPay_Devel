IF NOT EXISTS(SELECT 1 FROM CapsPay.Schedule_Jobs WHERE Schedule_Job IN ('Auto_Checks_Print') AND Is_Deleted = 0)
BEGIN
INSERT INTO CapsPay.Schedule_Jobs
        ( Schedule_Job ,
          Created_On ,
          Created_By ,
          Updated_On ,
          Updated_By ,
          Is_Deleted
        )
VALUES  ( 'Auto_Checks_Print' , -- Schedule_Job - varchar(200)
          GETDATE() , -- Created_On - datetime
          10347 , -- Created_By - int
          GETDATE() , -- Updated_On - datetime
          10347 , -- Updated_By - int
          0  -- Is_Deleted - bit
        )
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Schedule_Interval_Mapping  WHERE Schedule_Job_Id IN (SELECT sch_jobs.Schedule_Job_Id FROM CapsPay.Schedule_Jobs sch_jobs WHERE sch_jobs.Schedule_Job IN ('Auto_Checks_Print') AND sch_jobs.Is_Deleted = 0) AND Is_Deleted = 0)
BEGIN
INSERT INTO CapsPay.Schedule_Interval_Mapping
        ( Schedule_Job_Id ,
          ScheduleDay_Id ,
          Schedule_Interval_Id ,
          Is_Enabled ,
          Created_On ,
          Created_By ,
          Updated_On ,
          Updated_By ,
          Is_Deleted
        )
SELECT   (SELECT sch_jobs.Schedule_Job_Id FROM CapsPay.Schedule_Jobs sch_jobs WHERE sch_jobs.Schedule_Job IN ('Auto_Checks_Print') AND sch_jobs.Is_Deleted = 0) , -- Schedule_Job_Id - bigint
          sch_interval_map.ScheduleDay_Id , -- ScheduleDay_Id - bigint
          sch_interval_map.Schedule_Interval_Id , -- Schedule_Interval_Id - bigint
          0 as Is_Enabled , -- Is_Enabled - bit
          GETDATE() , -- Created_On - datetime
          10347 , -- Created_By - int
          GETDATE() , -- Updated_On - datetime
          10347 , -- Updated_By - int
          0  -- Is_Deleted - bit
FROM CapsPay.Schedule_Interval_Mapping sch_interval_map WHERE sch_interval_map.Schedule_Job_Id IN (SELECT sch_jobs.Schedule_Job_Id FROM CapsPay.Schedule_Jobs sch_jobs WHERE sch_jobs.Schedule_Job IN ('Auto_Funds_Receive') AND sch_jobs.Is_Deleted = 0);
END;

update im set Is_Enabled=1
From CapsPay.Schedule_Interval_mapping im
where schedule_job_id=4 and schedule_interval_id=1
and scheduleday_id not in (1,7)