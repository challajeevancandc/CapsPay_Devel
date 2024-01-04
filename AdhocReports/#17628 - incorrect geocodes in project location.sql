DROP TABLE IF EXISTS #tmp;
SELECT DISTINCT
       cl.Client_Id,
       cl.Am_Customer_Num,
       proj.Project_Id,
       proj.Proj_Name,
       projloc.Project_Location_Id,
       projloc.Zip,
       loc.Loc_Name,
       loc.Loc_State StateInProjectLocation,
       projloc.Geocode,
       st.State_Code StateAsPerGeocode,
       st.State_Num,
       usr.User_Id AS projectLocationLastUpdatedBy,
       projloc.Updated_On AS projectLocationLastUpdatedOn
INTO #tmp
FROM CapsPay.Cl_Project_Location projloc
    JOIN CapsPay.Pr_Tax_States st
        ON (
               COALESCE(projloc.Geocode, '') > ''
               AND SUBSTRING(projloc.Geocode, 1, 2) = st.State_Num
           )
    JOIN CapsPay.Su_Location loc
        ON loc.Location_Id = projloc.Location_Id
           AND loc.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = projloc.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
    LEFT JOIN CapsPay.Sys_Security_User usr
        ON usr.Security_User_Id = projloc.Updated_By
    LEFT JOIN HIST.Cl_Project_Location histprojloc
        ON histprojloc.Project_Location_Id = projloc.Project_Location_Id
WHERE loc.Loc_State != st.State_Code
      AND projloc.Is_Deleted = 0
--ORDER BY cl.Am_Customer_Num,proj.Proj_Name
ORDER BY projloc.Updated_On DESC;


DROP TABLE IF EXISTS #maxpaydate;
SELECT t.Project_Location_Id,
       MAX(pb.Batch_Id) AS maxbatchId,
       MAX(ig.Pay_Date) AS maxpaydate
INTO #maxpaydate
FROM #tmp t
    JOIN CapsPay.Pa_Batch pb
        ON pb.Project_Id = t.Project_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Batch_Id = pb.Batch_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Project_Location_Id = t.Project_Location_Id
           AND tcg.Is_Deleted = 0
           AND tch.Timecard_Header_Id = tcg.Timecard_Header_Id
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
GROUP BY t.Project_Location_Id;


SELECT t.*,
       mp.maxpaydate,
       mp.maxbatchId
FROM #tmp t
    LEFT JOIN #maxpaydate mp
        ON mp.Project_Location_Id = t.Project_Location_Id;