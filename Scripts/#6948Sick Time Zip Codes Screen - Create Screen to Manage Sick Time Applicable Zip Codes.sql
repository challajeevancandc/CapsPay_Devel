UPDATE zip SET Sick_Rule_Id=sr.Rule_Id,zip.is_deleted=0
FROM CapsPay.Sick_Time_City_Zip_Code_Mapping zip
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State = zip.State AND sr.City = zip.City