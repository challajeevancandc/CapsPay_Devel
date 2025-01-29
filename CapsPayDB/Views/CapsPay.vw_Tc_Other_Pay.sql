SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW CapsPay.vw_Tc_Other_Pay 
AS
SELECT   
tco.Timecard_Other_Pay_Id
,tco.Other_Pay_Definition_Id
,tco.Timecard_Header_Id
,tco.Timecard_Day_Id
,tco.Other_Pay_Date
,tco.Other_Pay_Rate
,CASE WHEN pb.Batch_Type ='Pensiononly' THEN 0 ELSE  tco.Other_Pay_Quantity   END AS Other_Pay_Quantity
,CASE WHEN pb.Batch_Type ='Pensiononly' THEN 0 ELSE tco.Other_Pay_Total_Gross END AS Other_Pay_Total_Gross
,tco.Tk1_Val
,tco.Tk2_Val
,tco.Tk3_Val
,tco.Tk4_Val
,tco.Tk5_Val
,tco.Tk6_Val
,tco.Tk7_Val
,tco.Tk8_Val
,tco.Tk9_Val
,tco.Tk10_Val
,tco.Is_Deleted
,tco.Update_Count
,tco.Updated_On
,tco.Updated_By
,tco.Temp_Id
,tco.Schedule_Occupation_Id
,tco.Work_State
,tco.Sort_Order
,tco.Is_Multiple
,tco.Is_Usage
,tco.Is_Session
,tco.Scale
,tco.Is_Vacation
,tco.Is_Holiday
,tco.Is_Misc
,tco.Is_Expense
,tco.Is_Taxable
,tco.Is_Compable
,tco.Is_Fringeable
,tco.Is_Commissionable
,tco.Is_Feesable
,tco.Rev_Mask
,tco.Exp_Mask
,tco.Rev_Mask_Corp
,tco.Exp_Mask_Corp
,tco.Is_Supplemental_Pay
,tco.Pay_Type_Id
,ISNULL(tco.is_worked_hours,0) AS is_worked_hours
,tco.Is_Nondiscretionary
FROM capspay.Tc_Other_Pay tco WITH (NOLOCK)
JOIN CapsPay.Tc_Timecard_Header AS tch WITH (NOLOCK)
ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
JOIN CapsPay.Pa_Batch  pb WITH (NOLOCK)
ON pb.Batch_Id = Tch.Batch_Id
