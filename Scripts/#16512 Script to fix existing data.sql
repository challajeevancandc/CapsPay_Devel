SELECT DISTINCT
    --tcg.Timecard_Gross_Id,
       tch.Batch_Id,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ps.Eor_Employee_Id,
       RIGHT(ps.Ssn, 4) AS last4ssn,
       ps.Last_Name,
       ps.First_Name,
       tcg.Work_State,
       tcg.Sick_Time_Hours,
       tcg.G_Hours,
       pay.Pay_Type,
       projloc.City,
       zip.City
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
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Id = proj.Project_Id
           AND proj.Is_Deleted = 0
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = projloc.State
           AND ISNULL(zip.City, '') = projloc.City
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
WHERE pay.Is_Deleted = 0
      AND pay.Pay_Type IN ( '704' ) --, 'sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
      AND ig.Is_Sent_To_Accounting = 1;








SELECT DISTINCT
    --tcg.Timecard_Gross_Id,
       tch.Batch_Id,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ps.Eor_Employee_Id,
       RIGHT(ps.Ssn, 4) AS last4ssn,
       ps.Last_Name,
       ps.First_Name,
       tcg.Work_State,
       tcg.Sick_Time_Hours,
       tcg.G_Hours,
       pay.Pay_Type,
       projloc.City,
       zip.City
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
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Id = proj.Project_Id
           AND proj.Is_Deleted = 0
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = projloc.State
           AND ISNULL(zip.City, '') = projloc.City
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
WHERE pay.Is_Deleted = 0
      AND pay.Pay_Type IN ( 'sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
      AND ig.Is_Sent_To_Accounting = 1;
