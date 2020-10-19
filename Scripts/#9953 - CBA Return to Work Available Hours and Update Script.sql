SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
    DROP TABLE #tmp;

	DECLARE @today DATE= DATEADD(DAY,IIF(DATENAME(WEEKDAY,getdate())='Saturday',-1,
                   IIF(DATENAME(WEEKDAY,getdate())='Sunday',-2,
				   IIF(DATENAME(WEEKDAY,getdate())='Monday',-3,
				   IIF(DATENAME(WEEKDAY,getdate())='Tuesday',-4,
				   IIF(DATENAME(WEEKDAY,getdate())='Wednesday',-5,
				   IIF(DATENAME(WEEKDAY,getdate())='Thursday',-6,
				   IIF(DATENAME(WEEKDAY,getdate())='Friday',-7,8))))))),getdate());
    ;WITH employeemaxbatch
    AS (SELECT ps.Eor_Employee_Id,
               MAX(tch.Batch_Id) AS maxbatchId
        FROM CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = tcg.Contract_Id
                   AND cont.Is_Deleted = 0
            JOIN CapsPay.Hg_Contract_Type conttype
                ON conttype.Contract_Type_Id = cont.Contract_Type_Id
                   AND conttype.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tcg.Union_Local_Id
                   AND un.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
              AND conttype.Contract_Type = 'FEATURES/TELEVISION'
              AND un.Union_Id NOT IN ( 'NON', 'WGA' )
              AND ps.Pay_Date >= '09/01/2020'
              AND ps.Pay_Date <= @today
        GROUP BY ps.Eor_Employee_Id),
          CategoryByEmployee
    AS (SELECT DISTINCT
               RIGHT(ps.Ssn, 4) AS Last4SSN,
               ps.First_Name,
               ps.Last_Name,
               emppb.Eor_Employee_Id,
               IIF(
                   sched.Schedule_Code LIKE 'A%'
                   AND sched.Schedule_Name LIKE '%daily%',
                   1,
                   IIF(
                       sched.Schedule_Code LIKE 'B%'
                       AND sched.Schedule_Name LIKE '%weekly%',
                       2,
                       IIF(sched.Schedule_Code LIKE 'C%' AND sched.Schedule_Name LIKE '%ON-CALL%', 3, 0))) AS Category
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN employeemaxbatch emppb
                ON emppb.Eor_Employee_Id = ps.Eor_Employee_Id
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND emppb.maxbatchId = tch.Batch_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            JOIN CapsPay.Hg_Union_Contract uncont
                ON uncont.Contract_Id = tcg.Contract_Id
                   AND uncont.Union_Local_Id = tcg.Union_Local_Id
                   AND uncont.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule sched
                ON sched.Union_Contract_Id = uncont.Union_Contract_Id
                   AND sched.Is_Deleted = 0
            JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = tcg.Contract_Id
                   AND cont.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tcg.Union_Local_Id
                   AND un.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Id = sched.Schedule_Id
                   AND sched_occ.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
        WHERE ps.Is_Deleted = 0)
SELECT CategoryByEmployee.Last4SSN,
       CategoryByEmployee.First_Name,
       CategoryByEmployee.Last_Name,
       CategoryByEmployee.Eor_Employee_Id,
       CategoryByEmployee.Category,
       IIF(CategoryByEmployee.Category IN ( 1, 2 ), 80.00, IIF(CategoryByEmployee.Category = 3, 120.00, 0.00)) AS CBAReturntoWorkAvailableHours,
       0 AS PaymentType604Hours,
       IIF(CategoryByEmployee.Category IN ( 1, 2 ), 80.00, IIF(CategoryByEmployee.Category = 3, 120.00, 0.00)) AS Balance
INTO #tmp
FROM CategoryByEmployee
WHERE CategoryByEmployee.Category IN ( 1, 2, 3 )
ORDER BY CategoryByEmployee.Last4SSN,
         CategoryByEmployee.First_Name,
         CategoryByEmployee.Last_Name,
         CategoryByEmployee.Category;

UPDATE emp
SET emp.Check_Memo = 'CBA Return to Work Paid Sick Leave Available Hours '
                     + IIF(cbe.Category IN ( 1, 2 ), '80.00', IIF(cbe.Category = 3, '120.00', '0.00')) + '*'
FROM CapsPay.Eo_Eor_Employee emp
    JOIN #tmp cbe
        ON emp.Eor_Employee_Id = cbe.Eor_Employee_Id;