UPDATE CapsPay.Schedule_Interval_Mapping
                                SET    is_enabled = 0
                                WHERE  schedule_job_id = (SELECT TOP 1 schedule_job_id
                                                              FROM   CapsPay.Schedule_Jobs
                                                              WHERE  schedule_job = 'FMS_Invoice_Upload') 
															  
															  
															  
															  
UPDATE CapsPay.Schedule_Interval_Mapping
                                SET    is_enabled = 1
                                WHERE  schedule_interval_id IN (SELECT schedule_interval_id
                                                                FROM   CapsPay.Schedule_Intervals
                                                                WHERE  schedule_interval = '02:00')
                                       AND schedule_job_id = (SELECT TOP 1 schedule_job_id
                                                              FROM   CapsPay.Schedule_Jobs
                                                              WHERE  schedule_job = 'FMS_Invoice_Upload') 