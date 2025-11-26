UPDATE CapsPay.Tc_Timecard_Msgs
SET Severity = 'V'
WHERE Severity = 'W'
  AND Process_Type = 'FPSERRORS'
  AND Is_Deleted = 0;