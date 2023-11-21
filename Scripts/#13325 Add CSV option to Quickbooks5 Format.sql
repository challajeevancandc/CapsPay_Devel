
DECLARE @Report_Id BigInt;
--
-- TICKET #13325 add CSV option to QUICKBOOKS5 format
--
-- Deployment script:  copy parameters and options used in the Telemax3 format
/*
SELECT * FROM CapsPay.Ax_Disk_Format WHERE Disk_Format like '%QUICKBOOKs5%' AND Is_Deleted = 0
SELECT * FROM [CapsPay].[rp_report] where Report_Name like '%Quickbooks5%'
*/

SELECT @Report_ID = Report_ID FROM [CapsPay].[rp_report] where Report_Name = 'Cost Code Export (Quickbooks5)' AND Is_Deleted = 0
SELECT @Report_ID

UPDATE [CapsPay].[rp_report] SET Report_Formats = 'TXT,CSV' WHERE Report_ID = @Report_ID
