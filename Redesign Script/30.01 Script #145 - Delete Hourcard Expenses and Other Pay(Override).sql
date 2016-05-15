UPDATE CapsPay.Tc_Expense
SET Is_Deleted=91
FROM CapsPay.Tc_Expense tce
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
WHERE ISNULL(tch.Timecard_Type_Id,0)=5
AND tch.Prev_Timecard_Type_Id IS NOT NULL
AND tce.Is_Deleted=0


UPDATE CapsPay.Tc_Other_Pay
SET Is_Deleted=91
FROM CapsPay.Tc_Other_Pay tce
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
WHERE ISNULL(tch.Timecard_Type_Id,0)=5
AND tch.Prev_Timecard_Type_Id IS NOT NULL
AND tce.Is_Deleted=0