
------------------------------------------------------check upload--------------------------------------
USE Caps_Pay_Payroll_Stage
DROP TABLE IF EXISTS dbo.checks_uploaded
SELECT DISTINCT TOP 5000
       ps.Pay_Sheet_Id
	   INTO dbo.checks_uploaded
FROM CapsPay.Ps_Pay_Sheet ps
WHERE ps.Is_Deleted = 0
      AND File_Reference_Id IS NOT NULL
      AND FMS_Upload_Initiated_On IS NOT NULL
      AND Fms_File_Uploaded_On IS NOT NULL
ORDER BY ps.Pay_Sheet_Id DESC;

TRUNCATE TABLE ADMINDB.dbo.checks_uploaded
INSERT INTO ADMINDB.dbo.checks_uploaded
(
    Pay_Sheet_Id
)
SELECT Pay_Sheet_Id FROM dbo.checks_uploaded

--SELECT Pay_Sheet_Id INTO dbo.checks_uploaded FROM ADMINDB.dbo.checks_uploaded


UPDATE ps
       SET ps.File_Reference_Id = NULL,
	   ps.FMS_Upload_Initiated_On = NULL,
	   ps.Fms_File_Uploaded_On = NULL
FROM CapsPay.Ps_Pay_Sheet ps
JOIN dbo.checks_uploaded ck
ON ck.Pay_Sheet_Id = ps.Pay_Sheet_Id
 
 
USE Caps_Pay_Payroll_Stage
SELECT ps.File_Reference_Id,
       ps.FMS_Upload_Initiated_On,
       ps.Fms_File_Uploaded_On
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN dbo.checks_uploaded chk
        ON chk.Pay_Sheet_Id = ps.Pay_Sheet_Id
WHERE ps.Is_Deleted = 0
      AND File_Reference_Id IS NOT NULL
      AND FMS_Upload_Initiated_On IS NOT NULL
      AND Fms_File_Uploaded_On IS NOT NULL
ORDER BY 3 DESC;

-----------------------------invoice upload------------------------

USE Caps_Pay_Payroll_Stage
DROP TABLE IF EXISTS dbo.invoice_upload
SELECT DISTINCT TOP 50
       ig.Invoice_Group_Id
	   INTO dbo.invoice_upload
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.File_Reference_Id IS NOT NULL
      AND Is_Ready_To_Push_Fms = 0
ORDER BY ig.Invoice_Group_Id DESC;
 
 TRUNCATE TABLE ADMINDB.dbo.invoice_upload
INSERT INTO ADMINDB.dbo.invoice_upload
(
    Invoice_Group_Id
)
SELECT Invoice_Group_Id FROM dbo.invoice_upload
--SELECT Invoice_Group_Id into dbo.invoice_upload FROM ADMINDB.dbo.invoice_upload

 
UPDATE ig
SET    ig.File_Reference_Id=NULL,
       Fms_File_Uploaded_On=NULL,
       Batch_Entry_File_Reference_Id=NULL,
       Cost_Code_File_Reference_Id=NULL,
       Is_Ready_To_Push_Fms=1
FROM CapsPay.Pr_Invoice_Group ig
JOIN invoice_upload inv
ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
 
SELECT ig.Invoice_Group_Id,ig.*
FROM invoice_upload inv
JOIN CapsPay.Pr_Invoice_Group ig
ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
WHERE ig.Is_Ready_To_Push_Fms =0
---------------------------------------------------------------
