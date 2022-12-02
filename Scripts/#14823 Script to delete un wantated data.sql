UPDATE CapsPay.Tc_Timecard_Msgs
SET Is_Deleted=1
WHERE Compute_Msg='java.lang.NullPointerException'
AND Is_Deleted=0