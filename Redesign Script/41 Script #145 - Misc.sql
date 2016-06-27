ALTER TABLE CapsPay.Eo_Eor_Employee ADD Source Varchar(10)
GO
Alter TABLE CapsPay.Pa_Batch ADD Source Varchar(10)
GO

UPDATE CapsPay.Pr_Tax_States
SET State_Name = REPLACE(State_Name,' ','')


CREATE TABLE [CapsPay].[Rp_Submit_Report_Audit](
	[Report_Audit_Id] [INT] IDENTITY(7731459,1) PRIMARY KEY,
	[File_Name] [VARCHAR](128) NULL,
	[File_Ext] [VARCHAR](8) NULL,
	[Report_Id] [INT] NULL,
	[Report_Name_Id] [VARCHAR](100) NULL,
	[Security_User_Id] [INT] NULL,
	[Eor_Id] [TINYINT] NULL,
	[Invoice_Group_Id] [BIGINT] NULL,
	[Report_Params] [VARCHAR](4000) NULL,
	[Created_On] [DATETIME] NULL,
	[Report_Complete_Datetime] [DATETIME] NULL,
	[Build_Elap_Time] [TIME](7) NULL,
	[Report_Submit_Type] [VARCHAR](45) NULL,
	[Is_Crystal] [BIT] NULL,
	[Is_Pdf_Only] [BIT] NULL,
	[Is_User_Viewable] [BIT] NULL,
	[Viewed_Datetime] [DATETIME] NULL,
	[Viewer_Id] [INT] NULL,
	[Viewed_Count] [SMALLINT] NULL,
	[Remove_Datetime] [DATETIME] NULL,
	[Report_Group_Id] [SMALLINT] NULL,
	[Project_Id] [INT] NULL,
	[Batch_Id] [BIGINT] NULL,
	[Is_Error] [BIT] NULL
) ON [PRIMARY]


UPDATE CapsPay.Cl_Client
SET Start_Of_Producers_Week=NULL
WHERE YEAR(Start_Of_Producers_Week)<1970


UPDATE CapsPay.Hg_Ot_Rule_Detail
SET Is_Travel_In_Min_Call = COALESCE(Is_Travel_In_Min_Call, 0), Is_Apply_Ot_Ceiling = COALESCE(Is_Apply_Ot_Ceiling, 0),
Is_Travel_Outside_Mc_Counts_To_Gold = COALESCE(Is_Travel_Outside_Mc_Counts_To_Gold, 0)


UPDATE CapsPay.Eo_Eor_Employee_W4_Fed
SET Sui_State=NULL
WHERE (Sui_State='' OR Sui_State=' ')

UPDATE CapsPay.Eo_Eor_Employee_W4_Fed
SET Filing_Status=NULL
WHERE (Filing_Status='' OR Filing_Status=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Ethnicity=NULL
WHERE (Ethnicity='' OR Ethnicity=' ')

UPDATE CapsPay.Eo_Eor_Employee_Address
SET State=NULL
WHERE (State='' OR State=' ')

UPDATE CapsPay.Eo_Eor_Employee_Address
SET Country=NULL
WHERE (Country='' OR Country=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Citizen_Status=NULL
WHERE (Citizen_Status='' OR Citizen_Status=' ')

UPDATE CapsPay.Eo_Eor_Employee
SET Status=NULL
WHERE (Status='' OR Status=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document=NULL
WHERE (A_Document='' OR A_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document=NULL
WHERE (B_Document='' OR B_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document=NULL
WHERE (C_Document='' OR C_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET State=NULL
WHERE (State='' OR State=' ')


UPDATE CapsPay.Eo_Eor_Employee_Master
SET Phone1 = NULL
WHERE (Phone1='' OR Phone1=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Phone2 = NULL
WHERE (Phone2='' OR Phone2=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Email = NULL
WHERE (Email='' OR Email=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Home_Venue = NULL
WHERE (Home_Venue='' OR Home_Venue=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Home_Division = NULL
WHERE (Home_Division='' OR Home_Division=' ')

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Home_Department = NULL
WHERE (Home_Department='' OR Home_Department=' ')


UPDATE CapsPay.Eo_Eor_Employee_Master
SET Middle_Initial = NULL
WHERE (Middle_Initial='' OR Middle_Initial=' ')


UPDATE CapsPay.Eo_Eor_Employee
SET Warning_Message = NULL
WHERE (Warning_Message='' OR Warning_Message=' ')

UPDATE CapsPay.Eo_Eor_Employee
SET Check_Memo = NULL
WHERE (Check_Memo='' OR Check_Memo=' ')

UPDATE CapsPay.Eo_Eor_Employee_Address
SET Addr_Line_1 = NULL
WHERE (Addr_Line_1='' OR Addr_Line_1=' ')

UPDATE CapsPay.Eo_Eor_Employee_Address
SET Addr_Line_2 = NULL
WHERE (Addr_Line_2='' OR Addr_Line_2=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document = NULL
WHERE (A_Document='' OR A_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document = NULL
WHERE (B_Document='' OR B_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document = NULL
WHERE (C_Document='' OR C_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Issuing_Authority = NULL
WHERE (A_Issuing_Authority='' OR A_Issuing_Authority=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Issuing_Authority = NULL
WHERE (B_Issuing_Authority='' OR B_Issuing_Authority=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Issuing_Authority = NULL
WHERE (C_Issuing_Authority='' OR C_Issuing_Authority=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document_Num = NULL
WHERE (A_Document_Num='' OR A_Document_Num=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document_Num = NULL
WHERE (B_Document_Num='' OR B_Document_Num=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document_Num = NULL
WHERE (C_Document_Num='' OR C_Document_Num=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document = NULL
WHERE (A_Document='' OR A_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document = NULL
WHERE (B_Document='' OR B_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document = NULL
WHERE (C_Document='' OR C_Document=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Issuing_Authority = NULL
WHERE (A_Issuing_Authority='' OR A_Issuing_Authority=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Issuing_Authority = NULL
WHERE (B_Issuing_Authority='' OR B_Issuing_Authority=' ')

UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Issuing_Authority = NULL
WHERE (C_Issuing_Authority='' OR C_Issuing_Authority=' ')

DROP TABLE CapsPay.Tc_Timecard_Billing_Fringe


UPDATE CapsPay.rp_report_param SET Is_Deleted=1 WHERE Report_Id =994 AND Param_Id=52

UPDATE CapsPay.rp_report_param SET Is_Deleted=1 WHERE Report_Id =997 AND Param_Id=16