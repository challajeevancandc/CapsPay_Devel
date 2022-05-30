--------------------------------------------------------------------------------------------------------
----Cl_Client Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Cl_Client
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Cl_Client
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Cl_Client SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Cl_Client
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Cl_Client
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Cl_Client
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Cl_Client
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Cl_Client, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

----Cl_Client_Billing_Contact Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Cl_Client_Billing_Contact
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Cl_Client_Billing_Contact
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Cl_Client_Billing_Contact SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Cl_Client_Billing_Contact
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Cl_Client_Billing_Contact
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Cl_Client_Billing_Contact
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Cl_Client_Billing_Contact
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Cl_Client_Billing_Contact, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------



--------------------------------------------------------------------------------------------------------
----Cl_Client_Contract Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Cl_Client_Contract
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Cl_Client_Contract
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Cl_Client_Contract SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Cl_Client_Contract
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Cl_Client_Contract
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Cl_Client_Contract
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Cl_Client_Contract
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Cl_Client_Contract, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
----ps_pay_sheet Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.ps_pay_sheet
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.ps_pay_sheet
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.ps_pay_sheet SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.ps_pay_sheet
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.ps_pay_sheet
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.ps_pay_sheet
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.ps_pay_sheet
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.ps_pay_sheet, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------


--------------------------------------------------------------------------------------------------------
----ps_payment Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.ps_payment
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.ps_payment
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.ps_payment SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.ps_payment
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.ps_payment
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.ps_payment
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.ps_payment
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.ps_payment, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------


--------------------------------------------------------------------------------------------------------
----Eo_Eor_Employee_Payment Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Eo_Eor_Employee_Payment
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee_Payment
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Eo_Eor_Employee_Payment SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Payment
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee_Payment
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Payment
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Payment
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Eo_Eor_Employee_Payment, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
----Eo_Eor_Employee Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Eo_Eor_Employee
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Eo_Eor_Employee SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Eo_Eor_Employee
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Eo_Eor_Employee
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Eo_Eor_Employee
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Eo_Eor_Employee, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
----cl_project Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.cl_project
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.cl_project
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.cl_project SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.cl_project
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.cl_project
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.cl_project
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.cl_project
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.cl_project, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------


--------------------------------------------------------------------------------------------------------
----Eo_Eor_Employee_Master Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Eo_Eor_Employee_Master
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee_Master
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Eo_Eor_Employee_Master SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Master
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee_Master
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Master
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Master
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Eo_Eor_Employee_Master, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------



