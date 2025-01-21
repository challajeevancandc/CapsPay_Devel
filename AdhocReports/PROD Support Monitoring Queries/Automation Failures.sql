 
/*timecard review files not uploaded to studio*/
SELECT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On) AS createdDate,COUNT(*) AS c
FROM CapsPay.File_Input finp
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = finp.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE finp.Is_Deleted=0 AND finp.File_Type LIKE '%TIMECARD_REVIEW%'
AND finp.File_Reference_Id IS NULL
GROUP BY cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On)
ORDER BY createdDate DESC;
 
 
/*timecard review files uploaded to studio but stuck in progress*/
SELECT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On) AS createdDate,COUNT(*) AS c
FROM CapsPay.File_Input finp
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = finp.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE finp.Is_Deleted=0 AND finp.File_Type LIKE '%TIMECARD_REVIEW%'
AND finp.Is_File_Upload_In_Progress=1 AND finp.File_Reference_Id IS NOT NULL
GROUP BY cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On)
ORDER BY createdDate DESC;
 
/*timecard review files uploaded to studio and not in progress, but review not completed*/
SELECT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On) AS createdDate,COUNT(*) AS c
FROM CapsPay.File_Input finp
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = finp.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE finp.Is_Deleted=0 AND finp.File_Type LIKE '%TIMECARD_REVIEW%'
AND finp.Is_File_Upload_In_Progress=0 AND finp.File_Reference_Id IS NOT NULL AND finp.Is_Reviewed=0
GROUP BY cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On)
ORDER BY createdDate DESC;


/*batch upload files not uploaded to FMS*/
SELECT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On) AS createdDate,COUNT(*) AS c
FROM CapsPay.File_Input finp
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = finp.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE finp.Is_Deleted=0 AND finp.File_Type LIKE '%Batch_Upload%'
AND finp.File_Reference_Id IS NULL
GROUP BY cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On)
ORDER BY createdDate DESC;

/*payroll backup upload files not uploaded to FMS*/
SELECT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On) AS createdDate,COUNT(*) AS c
FROM CapsPay.File_Input finp
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = finp.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE finp.Is_Deleted=0 AND finp.File_Type LIKE '%Payroll_Backup%'
AND finp.File_Reference_Id IS NULL
GROUP BY cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,proj.Project_Id,proj.Proj_Name,pb.Batch_Id,CONVERT(DATE,finp.Created_On)
ORDER BY createdDate DESC;

/*Duplicate FedW4 records  */
select w42.Eor_Employee_Id,w42.effective_date,count(*) rec
from capspay.eo_eor_employee_w4_fed w41
join capspay.eo_eor_employee_w4_fed w42 on w42.Eor_Employee_Id=w41.Eor_Employee_Id
and w42.Is_Deleted=0 
and w42.eor_employee_w4_fed_id !=w41.eor_employee_w4_fed_id
and w42.Effective_Date=w41.Effective_Date
and w42.Last_Payroll_Input_Id is not null
group by w42.Eor_Employee_Id,w42.effective_date
having count(*)>1
order by 2;
