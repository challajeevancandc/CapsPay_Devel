UPDATE CapsPay.Schedule_Interval_Mapping
SET Is_Enabled=1
WHERE Schedule_Job_Id=1

UPDATE im SET im.Is_Enabled=0
FROM CapsPay.Schedule_Jobs job
JOIN CapsPay.Schedule_Interval_Mapping im ON im.Schedule_Job_Id = job.Schedule_Job_Id AND im.Is_Deleted=0
JOIN CapsPay.Schedule_Intervals interv ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id AND interv.Is_Deleted=0
WHERE job.Schedule_Job_Id=1 AND im.Is_Enabled=1
AND RIGHT(interv.Schedule_Interval,2)!='00'

UPDATE CapsPay.Schedule_Interval_Mapping
SET Is_Enabled=1
WHERE Schedule_Job_Id=2

UPDATE im SET im.Is_Enabled=0
FROM CapsPay.Schedule_Jobs job
JOIN CapsPay.Schedule_Interval_Mapping im ON im.Schedule_Job_Id = job.Schedule_Job_Id AND im.Is_Deleted=0
JOIN CapsPay.Schedule_Intervals interv ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id AND interv.Is_Deleted=0
WHERE job.Schedule_Job_Id=2 AND im.Is_Enabled=1
AND RIGHT(interv.Schedule_Interval,2)!='30'