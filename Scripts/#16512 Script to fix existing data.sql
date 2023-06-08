
DROP TABLE IF EXISTS #704
SELECT ig.Client_Id,
       ps.Eor_Employee_Id,
       CASE
           WHEN schde.Description LIKE '%exempt%'
                OR ig.Eor_Id = 3 THEN
               1
           ELSE
               0
       END AS isexempt,
       SUM(tcg.G_Hours) AS sick_taken_hours
INTO #704
FROM CapsPay.Pr_Pay_Type pay
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Pay_Type_Id = pay.Pay_Type_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = ig.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Hg_Schedule_Occupation schde
        ON schde.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
           AND schde.Is_Deleted = 0
WHERE pay.Is_Deleted = 0
      AND pay.Pay_Type IN ( '704' ) --, 'sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
	  AND YEAR(tcg.Work_Start_Date)='2023'
      AND ig.Is_Sent_To_Accounting = 1
GROUP BY ig.Client_Id,
         ps.Eor_Employee_Id ,
CASE
       WHEN schde.Description LIKE '%exempt%'
            OR ig.Eor_Id = 3 THEN
           1
       ELSE
           0
   END;



DROP TABLE IF EXISTS #sick1
SELECT ig.Client_Id,
       ps.Eor_Employee_Id,
       pay.Pay_Type,

       CASE
           WHEN schde.Description LIKE '%exempt%'
                OR ig.Eor_Id = 3 THEN
               1
           ELSE
               0
       END AS isexempt,
       SUM(tcg.G_Hours) AS sick_taken_hours
INTO #sick1
FROM CapsPay.Pr_Pay_Type pay
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Pay_Type_Id = pay.Pay_Type_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = ig.Project_Id
           AND proj.Is_Deleted = 0
     JOIN CapsPay.Hg_Schedule_Occupation schde
        ON schde.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
           AND schde.Is_Deleted = 0
WHERE pay.Is_Deleted = 0
      --AND tch.Eor_Employee_Id = 1887990
      AND pay.Pay_Type IN ( 'SICK1' ) --, 'sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
      AND ig.Is_Sent_To_Accounting = 1
GROUP BY ig.Client_Id,
         pay.Pay_Type,
         ps.Eor_Employee_Id,
CASE
       WHEN schde.Description LIKE '%exempt%'
            OR ig.Eor_Id = 3 THEN
           1
       ELSE
           0
   END;



--SELECT SUM(G_Hours) AS '704'
--FROM CapsPay.Tc_Timecard_Gross tcg
--WHERE tcg.Pay_Type = '704'     -- AND YEAR(ps.Pay_Date) = '2023'
--	  AND YEAR(tcg.Work_Start_Date)='2023';

--SELECT tch.Eor_Employee_Id,SUM(G_Hours) AS sick1
--FROM CapsPay.Tc_Timecard_Gross tcg JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
--AND tch.Is_Deleted=0
--WHERE Pay_Type = 'sick1'
--AND tcg.Is_Deleted=0 AND tch.Is_Sick_Time_Processed=1
--GROUP BY
--tch.Eor_Employee_Id
--;


--SELECT SUM(sick_taken_hours)
--FROM #704

--SELECT Eor_Employee_Id,SUM(sick_taken_hours)
--FROM #sick1
--GROUP BY
--Eor_Employee_Id

--SELECT * FROM CapsPay.Ps_Pay_Sheet WHERE Eor_Employee_Id=1887990