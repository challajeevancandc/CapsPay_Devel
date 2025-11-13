UPDATE CapsPay.Sys_System_Status
SET System_Message = 'Now you can enter employees'' in/out times in minutes to match the timecards. Use the toggle button at the timecard level to switch between military minutes or the default military decimals.',
    Is_Deleted = 0,
    Updated_On = GETDATE(),
    Updated_By = 53042
WHERE System_Status_Id = 1;