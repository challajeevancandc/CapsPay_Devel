SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [CapsPay].[Em_Employee_History](
	[Employee_History_Id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Employee_Id] [INT] NOT NULL,
	[Client_Id] [INT] NULL,
	[Last_Name] [VARCHAR](50) NULL,
	[First_Name] [VARCHAR](50) NULL,
	[Ssn] [VARCHAR](20) NULL,
	[Wcomp_Type_Code] [VARCHAR](15) NULL,
	[Am_Employee_Num] [VARCHAR](15) NULL,
	[Email] [VARCHAR](100) NULL,
	[Suta_State] [VARCHAR](2) NULL,
	[Is_Corp_Ind] [BIT] NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	[Eor_Employee_Id] [INT] NULL,
	[Source] [VARCHAR](50) NULL,
	[Is_Draft] [BIT] NULL CONSTRAINT [DF_Em_Employee_History_Is_Draft] DEFAULT(0)
) ON [PRIMARY]

GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Em_Employee_History] ADD CONSTRAINT [PK_Em_Employee_History] PRIMARY KEY CLUSTERED  ([Employee_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_History_Ssn_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Em_Employee_History] ([Ssn], [Is_Deleted],[Last_Name], [First_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_History_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Em_Employee_History] ([Is_Deleted],[Last_Name], [First_Name]) INCLUDE ([Ssn]) ON [PRIMARY]
GO
SET ANSI_PADDING OFF
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Em_Employee_History]
ON [CapsPay].[Em_Employee_History]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Em_Employee_History
    (
        Employee_History_Id,
        Employee_Id,
        Client_Id,
        Last_Name,
        First_Name,
        Ssn,
        Wcomp_Type_Code,
        Am_Employee_Num,
        Email,
        Suta_State,
        Is_Corp_Ind,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Eor_Employee_Id,
        Source,
        Is_Draft
    )
    SELECT dd.Employee_History_Id,
           dd.Employee_Id,
           dd.Client_Id,
           dd.Last_Name,
           dd.First_Name,
           dd.Ssn,
           dd.Wcomp_Type_Code,
           dd.Am_Employee_Num,
           dd.Email,
           dd.Suta_State,
           dd.Is_Corp_Ind,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Eor_Employee_Id,
           dd.Source,
           dd.Is_Draft
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Employee_History_Id = dd.Employee_History_Id
    WHERE (
              ISNULL(id.Employee_Id, 0) != ISNULL(dd.Employee_Id, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
              OR ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
              OR ISNULL(id.Ssn, '') != ISNULL(dd.Ssn, '')
              OR ISNULL(id.Wcomp_Type_Code, '') != ISNULL(dd.Wcomp_Type_Code, '')
              OR ISNULL(id.Am_Employee_Num, '') != ISNULL(dd.Am_Employee_Num, '')
              OR ISNULL(id.Email, '') != ISNULL(dd.Email, '')
              OR ISNULL(id.Suta_State, '') != ISNULL(dd.Suta_State, '')
              OR ISNULL(id.Is_Corp_Ind, 0) != ISNULL(dd.Is_Corp_Ind, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Source, '') != ISNULL(dd.Source, '')
              OR ISNULL(id.Is_Draft, 0) != ISNULL(dd.Is_Draft, 0)
          );
END;

GO

