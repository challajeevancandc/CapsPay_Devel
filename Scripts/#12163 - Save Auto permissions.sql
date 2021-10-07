--securables insert
Insert Into CapsPay.Sys_Security_Securable
(Securable_Name
,Description
,Is_Deleted
,Update_Count
,Updated_On
,Updated_By)
Values ('SaveAutoFinalize','Save Auto for finalize',0,0,getdate(),10347)

Insert Into CapsPay.Sys_Security_Securable
(Securable_Name
,Description
,Is_Deleted
,Update_Count
,Updated_On
,Updated_By)
Values ('SaveAutoChksPrint','Save Auto for checks print',0,0,getdate(),10347)

--url insert
set identity_insert capspay.api_urls on;
Insert Into capspay.api_urls
(API_URL_Id,URL,Description,Is_Deleted,Created_On,Created_By,Updated_On,Updated_By)
Select 648,'PREINVOICEAUDITCONTROLLER_GETOFFICEID','To get office id',0,getdate(),10347,GETDATE(),10347
UNION ALL
Select 649,'GTNCONTROLLER_SAVEPREINVOICEAUTOFIELDS','To save auto in pre-invoice',0,getdate(),10347,GETDATE(),10347
UNION ALL
Select 650,'GTNCONTROLLER_SAVEINVOICEAUTOFIELDS','To save auto in invoice',0,getdate(),10347,GETDATE(),10347
UNION ALL
Select 651,'GTNCONTROLLER_AUTOPRINTCHECKS','To save auto in pre-invoice',0,getdate(),10347,GETDATE(),10347

set identity_insert capspay.api_urls off;

--url and securable mapping
Insert Into CapsPay.Sys_Security_Securable_API_URL
(API_URL_Id, Sys_Security_Securable_Id, Is_Deleted, Created_On, Created_By, Updated_On, Updated_By)
Select 648,Security_Securable_Id,0,GETDATE(),10347,GETDATE(),10347
From CapsPay.Sys_Security_Securable
Where Securable_Name like '%SaveAuto%'
UNION ALL
Select 649,Security_Securable_Id,0,GETDATE(),10347,GETDATE(),10347
From CapsPay.Sys_Security_Securable
Where Securable_Name = 'SaveAutoFinalize'
UNION ALL
Select 650,Security_Securable_Id,0,GETDATE(),10347,GETDATE(),10347
From CapsPay.Sys_Security_Securable
Where Securable_Name = 'SaveAutoChksPrint'
UNION ALL
Select 651,Security_Securable_Id,0,GETDATE(),10347,GETDATE(),10347
From CapsPay.Sys_Security_Securable
Where Securable_Name in ('InvoicePrintChecks','InvoiceAllowOutstandingAmountCheckPrinting')