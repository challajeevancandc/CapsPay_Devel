UPDATE CapsPay.Tc_Timecard_Msgs
SET Severity = 'W'
WHERE Severity = 'V'
  AND Process_Type = 'FPSERRORS'
  AND Is_Deleted = 0;