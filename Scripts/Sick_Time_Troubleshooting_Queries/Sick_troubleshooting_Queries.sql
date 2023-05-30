SELECT ps.Eor_Employee_Id,
    --   cl.Am_Customer_Num,
    --   cl.Client_Id,
    --   pb.Batch_Id,
	   --tcg.Timecard_Header_Id,
	   --tcg.Timecard_Gross_Id,
    --   tcg.Work_State,
    --   zip.sick_rule_id,
    --   ps.Pay_Date,
    --   tcg.Work_Start_Date,
    --   tcg.Work_End_Date,
	   --tch.Is_Sick_Time_Processed,
    --   CASE
    --       WHEN pay.Is_Sicktime_Accrual = 1 THEN
    --           1
    --       ELSE
    --           0
    --   END AS paytype,
       --ing.Hold_Release_On,
	   --ps.Pay_Date,
	   sp.rule_id,
       SUM(tcg.Sick_Time_Hours) AS sickhours,
       SUM(tcg.G_Hours) AS workedhours
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ing
        ON ing.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ing.Is_Deleted = 0
    JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type_Id = tcg.Pay_Type_Id
           AND pay.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
           AND projloc.Project_Id = proj.Project_Id
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
   JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp 
   ON sp.Client_Id = cl.Client_Id AND sp.Eor_Employee_Id = ps.Eor_Employee_Id
WHERE 
ps.Eor_Employee_Id IN (602306)
AND 
cl.Client_Id=8112 AND sp.rule_id=8

      AND ing.Is_Sent_To_Accounting = 1
      AND
      (
          pay.Is_Sicktime_Accrual = 1
          OR pay.Pay_Type NOT  IN ( 'SICK', '91', '432', '328', '004' )
      )
      --AND ps.Pay_Date < '05/26/2023'
      --AND YEAR(ps.Pay_Date) = '2023'
GROUP BY ps.Eor_Employee_Id,
   --      cl.Am_Customer_Num,
         cl.Client_Id,
		 sp.rule_id--,
--		 ps.Pay_Date
		 ----ORDER BY ps.Eor_Employee_Id
   --      pb.Batch_Id,
		 --	   tcg.Timecard_Header_Id,
		 --	   tcg.Timecard_Gross_Id,
   --      tcg.Work_State,
   --      ps.Pay_Date,
   --      tcg.Work_Start_Date,
   --      tcg.Work_End_Date,
		 --	   tch.Is_Sick_Time_Processed,
   --      CASE
   --          WHEN pay.Is_Sicktime_Accrual = 1 THEN
   --              1
   --          ELSE
   --              0
   --      END,
   --      zip.sick_rule_id,
   --      ing.Hold_Release_On
--ORDER BY ps.Pay_Date,
--         tcg.Work_Start_Date,
--         tcg.Work_End_Date;

ORDER BY 
ps.Eor_Employee_Id







--SELECT t.*,sp.*,clsick.Front_Load_All_Employees,clsick.Max_Accrual_Per_Year,clempsick.Front_Load_Hours,clempsick.Max_Accrual_Per_Year
--FROM dbo.temptable t
--JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Employee_Accrual_Id=sp.Employee_Accrual_Id
--JOIN CapsPay.Cl_Client  cl ON cl.Client_Id = sp.Client_Id
--AND cl.Is_Deleted=0
--LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.Client_Id = cl.Client_Id
--AND clsick.Is_Deleted=0 AND clsick.Is_Active=1
--LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual clempsick ON clempsick.Eor_Employee_Id = t.Eor_Employee_Id
--AND clempsick.Client_Id = t.Client_Id
--AND clempsick.Is_Deleted=0 
--WHERE sp.Total_Worked_Hours!=t.Total_Worked_Hours
--AND sp.Total_Sick_Time_Availble>sp.Total_Worked_Hours
--ORDER BY sp.Eor_Employee_Id 