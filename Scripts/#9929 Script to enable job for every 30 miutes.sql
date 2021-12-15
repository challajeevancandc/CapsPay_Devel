update CapsPay.Schedule_Interval_Mapping set is_enabled = 1 where Schedule_Interval_Mapping_Id
in (SELECT im.Schedule_Interval_Mapping_Id
		FROM CapsPay.Schedule_Jobs j
		JOIN CapsPay.Schedule_Interval_Mapping im ON im.Schedule_Job_Id = j.Schedule_Job_Id AND im.Is_Deleted = 0
		JOIN CapsPay.Schedule_Intervals i ON i.Schedule_Interval_Id = im.Schedule_Interval_Id AND i.Is_Deleted=0
		JOIN CapsPay.Schedule_Days d ON d.Schedule_Day_Id=im.ScheduleDay_Id AND d.Is_Deleted=0
		WHERE j.Is_Deleted=0 
		AND j.Schedule_Job= 'FMS_Invoice_Upload'
		AND d.ScheduleDay= CASE WHEN DATEPART(WEEKDAY,GETDATE())=1 THEN 'SUN'
		                        WHEN DATEPART(WEEKDAY,GETDATE())=2 THEN 'MON'
		                        WHEN DATEPART(WEEKDAY,GETDATE())=3 THEN 'TUE'
		                        WHEN DATEPART(WEEKDAY,GETDATE())=4 THEN 'WED'
		                        WHEN DATEPART(WEEKDAY,GETDATE())=5 THEN 'THU'
		                        WHEN DATEPART(WEEKDAY,GETDATE())=6 THEN 'FRI'
		                        WHEN DATEPART(WEEKDAY,GETDATE())=7 THEN 'SAT' ELSE 'SUN' END)