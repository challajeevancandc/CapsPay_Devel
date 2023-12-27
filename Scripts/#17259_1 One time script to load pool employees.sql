UPDATE sp
SET sp.Updated_On = GETDATE(),
    sp.Is_Apply_Sick_Time = 0
FROM CapsPay.Pool_Employee_Sick_Time_Accrual sp
WHERE sp.Sick_Time_Rule_Id = 1
      AND sp.Client_Sick_Time_Pool_Id = 5
      AND sp.Is_Apply_Sick_Time = 1;
------------------------------------------------------------------------------------------------
UPDATE sp
SET sp.Available_Balance_Cap = 80,
    sp.Front_Load_Hours = 80,
    sp.Max_Accrual_Per_Year = 80,
    sp.Is_Apply_Sick_Time = 1,
    sp.Is_Force_Eligibility = 1,
    sp.Updated_On = GETDATE(),
    sp.Updated_By = 10347
FROM CapsPay.Pool_Employee_Sick_Time_Accrual sp
WHERE sp.Sick_Time_Rule_Id = 1
      AND sp.Client_Sick_Time_Pool_Id = 5
      AND sp.Eor_Employee_Id IN ( 1492356, 1492365, 1492426, 1492463, 1492480, 1492588, 1492608, 1492728, 1492737,
                                  1492750, 1492819, 1492870, 1492914, 1492981, 1492987, 1493026, 1496153, 1508126,
                                  1518465, 1525571, 1526612, 1537928, 1554678, 1579011, 1608673, 1610058, 1623662,
                                  1633179, 1633351, 1678822, 1704201, 1741214, 1763454, 1817906, 1829306, 1830598,
                                  1870018, 1871684, 1877385, 1878311, 1890525, 1907983, 1930701, 1940783
                                );
---------------------------------------------------------------------------------
INSERT INTO CapsPay.Pool_Employee_Sick_Time_Accrual
(
    Sick_Time_Rule_Id,
    Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Max_Accrual_Per_Year,
    Is_Apply_Sick_Time,
    Updated_On,
    Updated_By,
    Update_Count,
    Is_Deleted,
    Available_Balance_Cap,
    Front_Load_Hours,
    Is_Force_Eligibility
)
SELECT 1,
       5,
       ee.Eor_Employee_Id,
       80,
       1,
       GETDATE(),
       10347,
       0,
       0,
       80,
       80,
       1
FROM CapsPay.Eo_Eor_Employee ee
WHERE NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pool_Employee_Sick_Time_Accrual poolsr
    WHERE ee.Eor_Employee_Id = poolsr.Eor_Employee_Id
          AND poolsr.Is_Deleted = 0
)
      AND ee.Eor_Employee_Id IN ( 1492356, 1492365, 1492426, 1492463, 1492480, 1492588, 1492608, 1492728, 1492737,
                                  1492750, 1492819, 1492870, 1492914, 1492981, 1492987, 1493026, 1496153, 1508126,
                                  1518465, 1525571, 1526612, 1537928, 1554678, 1579011, 1608673, 1610058, 1623662,
                                  1633179, 1633351, 1678822, 1704201, 1741214, 1763454, 1817906, 1829306, 1830598,
                                  1870018, 1871684, 1877385, 1878311, 1890525, 1907983, 1930701, 1940783
                                );

