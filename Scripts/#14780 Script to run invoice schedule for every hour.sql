
UPDATE CapsPay.Schedule_Interval_Mapping SET Is_Enabled=0
WHERE Schedule_Job_Id=2


UPDATE im SET im.Is_Enabled=1
FROM CapsPay.Schedule_Interval_Mapping im 
JOIN CapsPay.Schedule_Intervals intrv ON intrv.Schedule_Interval_Id = im.Schedule_Interval_Id
WHERE im.Schedule_Job_Id=2 AND RIGHT(intrv.Schedule_Interval,2)='00'