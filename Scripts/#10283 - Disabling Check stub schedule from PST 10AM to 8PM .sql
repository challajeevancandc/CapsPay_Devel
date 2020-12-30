/*
--query to check the details
SELECT DISTINCT job.Schedule_Job,interval.Schedule_Interval,im.Is_Enabled,im.Schedule_Interval_Id,im.Schedule_Interval_Mapping_Id
FROM CapsPay.Schedule_Interval_Mapping im
JOIN CapsPay.Schedule_Jobs job ON job.Schedule_Job_Id = im.Schedule_Job_Id AND job.Is_Deleted=0
JOIN CapsPay.Schedule_Intervals interval ON interval.Schedule_Interval_Id = im.Schedule_Interval_Id AND interval.Is_Deleted=0
WHERE job.Schedule_Job='FMS_Checkstub_Upload' AND interval.Schedule_Interval IN ('10:00','16:00','18:00','19:00','20:00')
*/

UPDATE im SET im.Is_Enabled=0
FROM CapsPay.Schedule_Interval_Mapping im
JOIN CapsPay.Schedule_Jobs job ON job.Schedule_Job_Id = im.Schedule_Job_Id AND job.Is_Deleted=0
JOIN CapsPay.Schedule_Intervals interval ON interval.Schedule_Interval_Id = im.Schedule_Interval_Id AND interval.Is_Deleted=0
WHERE job.Schedule_Job='FMS_Checkstub_Upload' AND interval.Schedule_Interval IN ('10:00','16:00','18:00','19:00','20:00')