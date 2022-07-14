UPDATE im SET im.Is_Enabled=0
FROM CapsPay.Schedule_Interval_Mapping im
JOIN CapsPay.Schedule_Jobs job ON job.Schedule_Job_Id = im.Schedule_Job_Id AND job.Is_Deleted=0
JOIN CapsPay.Schedule_Days d ON d.Schedule_Day_Id=im.ScheduleDay_Id  AND d.Is_Deleted=0
JOIN CapsPay.Schedule_Intervals interv ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id AND interv.Is_Deleted=0
WHERE job.Schedule_Job='Auto_Checks_Print' AND im.Is_Enabled=1

UPDATE im SET im.Is_Enabled=1
--SELECT job.Schedule_Job,d.ScheduleDay,interv.Schedule_Interval,im.Is_Enabled
FROM CapsPay.Schedule_Interval_Mapping im
JOIN CapsPay.Schedule_Jobs job ON job.Schedule_Job_Id = im.Schedule_Job_Id AND job.Is_Deleted=0
JOIN CapsPay.Schedule_Days d ON d.Schedule_Day_Id=im.ScheduleDay_Id AND d.ScheduleDay NOT IN ('SUN','SAT') AND d.Is_Deleted=0
JOIN CapsPay.Schedule_Intervals interv ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id AND interv.Is_Deleted=0
WHERE job.Schedule_Job='Auto_Checks_Print' AND im.Is_Enabled=0
AND interv.Schedule_Interval<='09:30' AND interv.Schedule_Interval>'00:00'
and RIGHT(interv.Schedule_Interval,2) IN ('00','30')
--ORDER BY 2,3

