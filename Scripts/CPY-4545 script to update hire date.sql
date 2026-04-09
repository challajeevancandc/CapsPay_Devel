
;WITH HistoryOrdered
 AS (SELECT h.Eor_Employee_Id,
            h.Eor_Hire_Date,
            ROW_NUMBER() OVER (PARTITION BY h.Eor_Employee_Id ORDER BY h.Updated_On ASC) AS rn
     FROM HIST.Eo_Eor_Employee h
     WHERE h.Is_Deleted = 0),
      OriginalHire
 AS (SELECT Eor_Employee_Id,
            Eor_Hire_Date AS Original_Hire_Date
     FROM HistoryOrdered
     WHERE rn = 1)
UPDATE ee
SET ee.Eor_Hire_Date = oh.Original_Hire_Date,
    ee.Updated_On = GETDATE(),
    ee.Updated_By = 53042
FROM CapsPay.Eo_Eor_Employee ee
    JOIN OriginalHire oh
        ON oh.Eor_Employee_Id = ee.Eor_Employee_Id
WHERE ee.Is_Deleted = 0
      AND ee.Eor_Hire_Date <> oh.Original_Hire_Date;
