DECLARE @interv TIME='00:00:00.0000000'

--PRINT CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm'))
SET @interv = DATEADD(MINUTE,5,@interv)
WHILE(CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm'))!='00:00')
BEGIN
PRINT CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm'))
INSERT INTO CapsPay.Schedule_Intervals
(
    Schedule_Interval,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By,
    Is_Deleted
)
SELECT DISTINCT CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm')),   -- Schedule_Interval - varchar(50)
    GETDATE(),   -- Created_On - datetime
    10347,   -- Created_By - int
    GETDATE(),   -- Updated_On - datetime
    10347,   -- Updated_By - int
    0 -- Is_Deleted - bit
 WHERE NOT EXISTS
 (SELECT 1 FROM CapsPay.Schedule_Intervals AS schedinterv
 WHERE schedinterv.Schedule_Interval=CONCAT(FORMAT(@interv,'hh'),':',FORMAT(@interv,'mm')))
SET @interv = DATEADD(MINUTE,5,@interv)
END



