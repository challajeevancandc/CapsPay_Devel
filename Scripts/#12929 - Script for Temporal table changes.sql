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
----Ps_Pay_Sheet Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Ps_Pay_Sheet
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Ps_Pay_Sheet
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Ps_Pay_Sheet SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Ps_Pay_Sheet
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Ps_Pay_Sheet
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Ps_Pay_Sheet
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Ps_Pay_Sheet
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Ps_Pay_Sheet, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------


--------------------------------------------------------------------------------------------------------
----Ps_Payment Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Ps_Payment
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Ps_Payment
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Ps_Payment SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Ps_Payment
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Ps_Payment
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Ps_Payment
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Ps_Payment
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Ps_Payment, DATA_CONSISTENCY_CHECK = ON))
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
----Cl_Project Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Cl_Project
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Cl_Project
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Cl_Project SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Cl_Project
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Cl_Project
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Cl_Project
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Cl_Project
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Cl_Project, DATA_CONSISTENCY_CHECK = ON))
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



