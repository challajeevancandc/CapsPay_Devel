UPDATE CapsPay.Schedule_Interval_Mapping
                                SET    is_enabled = 0
                                WHERE  schedule_job_id = (SELECT TOP 1 schedule_job_id
                                                              FROM   CapsPay.Schedule_Jobs
                                                              WHERE  schedule_job = 'FMS_Checkstub_Upload')
															  										  
UPDATE CapsPay.Schedule_Interval_Mapping
                                SET    is_enabled = 1 WHERE  schedule_interval_id NOT IN (SELECT schedule_interval_id
                                                                FROM   CapsPay.Schedule_Intervals
                                                                WHERE  Schedule_Interval_Id BETWEEN 21 AND 41)
                                       AND schedule_job_id = (SELECT TOP 1 schedule_job_id
                                                              FROM   CapsPay.Schedule_Jobs
                                                              WHERE  schedule_job = 'FMS_Checkstub_Upload') 