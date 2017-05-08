CREATE TABLE CapsPay.Audit_Trail
(
Audit_ID [int]IDENTITY(1,1) NOT NULL,
Type char(1), 
Table_Name varchar(128), 
PrimaryKey_Field varchar(1000), 
PrimaryKey_Value varchar(1000), 
Field_Name varchar(128), 
Old_Value varchar(1000), 
New_Value varchar(1000), 
Updated_Date datetime DEFAULT (GetDate()), 
User_Id VARCHAR(128)
)
GO

