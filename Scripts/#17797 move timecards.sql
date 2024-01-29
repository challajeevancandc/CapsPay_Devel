UPDATE tch set tch.Batch_Id=1504175,tch.Updated_On=GETDATE(),tch.Updated_By=10347
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
WHERE tch.Batch_Id=1063005 AND tch.Is_Deleted=0
and ps.Eor_Employee_Id IN (1633816
,1835149
,1635647
,1795548
,1920849
,1770274
,1633815
,1823785
,1630424
,1872881
,1634194
,1860401
,1633888
,1633877
,1633957
,1740787
,1897181
,1549569
,1634165)