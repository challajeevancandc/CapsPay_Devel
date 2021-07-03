update tcg set Project_Employee_Id=1492030

from CapsPay.Tc_Timecard_Gross tcg
where Timecard_Header_Id in (2988680,2988682)
and tcg.Is_Deleted=0 and Project_Employee_Id=1506604