UPDATE CapsPay.Schedule_Interval_Mapping SET Is_Enabled = 1 WHERE Schedule_Interval_Mapping_Id
IN (SELECT 
		im.Schedule_Interval_Mapping_Id
		FROM CapsPay.Schedule_Jobs j
		JOIN CapsPay.Schedule_Interval_Mapping im ON im.Schedule_Job_Id = j.Schedule_Job_Id AND im.Is_Deleted = 0
		JOIN CapsPay.Schedule_Intervals i ON i.Schedule_Interval_Id = im.Schedule_Interval_Id AND i.Is_Deleted=0
		JOIN CapsPay.Schedule_Days d ON d.Schedule_Day_Id=im.ScheduleDay_Id AND d.Is_Deleted=0
		WHERE j.Is_Deleted=0 
		AND i.Schedule_Interval = '18:30'
		AND j.Schedule_Job= 'Auto_Funds_Receive'
		AND d.Schedule_Day_Id NOT IN (1,7))