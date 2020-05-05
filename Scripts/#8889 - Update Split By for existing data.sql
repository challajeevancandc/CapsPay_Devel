UPDATE CapsPay.Eo_Eor_Employee_Payment SET Split_By = 'F' WHERE Is_Deleted = 0 AND Split_By IS NULL

UPDATE CapsPay.Eo_Eor_Employee_Payment SET Percent_Amount = 0 WHERE Is_Deleted = 0 AND Percent_Amount IS NULL