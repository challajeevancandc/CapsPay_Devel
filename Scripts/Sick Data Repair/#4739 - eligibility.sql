UPDATE sp SET sp.Is_Eligible=0
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE ((Total_Sick_Time_Availble+prev_year_sick_time_available)-Total_Sick_Time_Taken)=0
AND Is_Eligible=1

UPDATE tcg
SET    tcg.Project_Location_Id = batchloc.Project_Location_Id
--SELECT DISTINCT --tch.Timecard_Header_Id
--pb.Batch_Id,projloc.Project_Id,batchloc.Project_Id
--cl.Am_Customer_Num,proj.Proj_Name,pb.Batch_Id,pb.Pay_Date,ps.Ssn,tcg.Timecard_Header_Id,tcg.Timecard_Gross_Id,tcg.Pay_Type,tcg.Work_Start_Date,tcg.Work_End_Date,batchloc.Project_Location_Id AS correct_Project_Location_Id,projloc.Project_Location_Id incorrect_project_locationid_mapped_to_gross,batchloc.Zip
FROM   CapsPay.Tc_Timecard_Header tch
       JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                             AND tcg.Is_Deleted = 0
       JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                   AND pb.Is_Deleted = 0
       JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                       AND proj.Is_Deleted = 0
       JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND projloc.Is_Deleted = 0
       JOIN CapsPay.Cl_Project_Location batchloc ON batchloc.Project_Id = pb.Project_Id
       JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
       JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                    AND cl.Is_Deleted = 0
WHERE  ISNULL(projloc.Project_Id, 0) != ISNULL(pb.Project_Id, 0)
       AND projloc.Location_Id = batchloc.Location_Id
       AND projloc.Zip = batchloc.Zip;