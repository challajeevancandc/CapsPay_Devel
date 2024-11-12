CREATE PROCEDURE CapsPay.usp_get_partial_shifts_by_timecard
(
@P_Timecard_Header_Id BIGINT
)
AS 
BEGIN
SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #temp
SELECT tcg.Work_Start_Date,tcg.Work_End_Date,SUM(tcg.G_Hours) AS units INTO #temp
FROM CapsPay.Tc_Timecard_Header tch 
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id AND tcg.Timecard_Header_Id = tcd.Timecard_Header_Id
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0 
JOIN CapsPay.Cl_Project cp ON cp.Project_Id = pb.Project_Id AND cp.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cp.Client_Id AND cl.Is_Deleted=0
AND tcg.Is_Deleted=0 
WHERE tch.Is_Deleted=0 AND tch.Timecard_Header_Id=@P_Timecard_Header_Id AND tcg.Is_Pensionable=1 AND cl.Has_Pay_Period=1 
AND ISNULL(cl.Pay_Period_SOW,'') != '' AND ISNULL(cl.Pay_Period_Start_Date,'')!=''
GROUP BY tcg.Work_Start_Date , tcg.Work_End_Date 

SELECT 
1 AS weekNumber, 
SUM(IIF(t.units<8,1,0)) AS partialShifts
FROM #temp t 
END

