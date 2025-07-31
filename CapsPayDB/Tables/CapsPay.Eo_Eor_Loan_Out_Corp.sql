CREATE TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp]
(
[Eor_Loan_Out_Corp_Id] [int] NOT NULL IDENTITY(12437, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Corp_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fed_Id] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] BIT NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Same_As_Permanent_Address] [bit] NULL CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_Is_Same_As_Permanent_Address] DEFAULT ((0)),
[Is_Same_As_Mailing_Address] [bit] NULL CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_Is_Same_As_Mailing_Address] DEFAULT ((0)),

[Last_Payroll_Input_Id] [bigint] NULL,
--[Valid_From] [datetime2](7) NULL, -- GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) NULL,-- GENERATED ALWAYS AS ROW END NOT NULL
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_W9_Received] [bit] NULL,
[Last_W9_Verified_Date] [date] NULL,
[Is_LOI_Received] [bit] NULL,
[LOI_Received_Date] [date] NULL,
[LOI_Expiry_Date] [date] NULL,
[LOI_Updated_By] [int] NULL,
[LOI_Updated_On] [datetime] NULL,
[Corporation_Type_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Loan_Out_Submitted_Date] [date] NULL
CONSTRAINT [PK_Eo_Eor_Loan_Out_Corp] PRIMARY KEY CLUSTERED
(
	[Eor_Loan_Out_Corp_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]/*,
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])*/
) ON [PRIMARY]
/*WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Loan_Out_Corp])
)
GO*/
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Corp_Name] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Corp_Name]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Country], [Eor_Id], [Eor_Loan_Out_Corp_Id], [Fed_Id], [Is_Active], [Is_Deleted], [State], [Update_Count], [Updated_By], [Updated_On], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Fed_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Fed_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Is_Deleted]) INCLUDE ([Corp_Name], [Fed_Id], [Addr_Line_1], [Addr_Line_2], [City], [State], [Zip], [Country], [Is_Active]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Is_Deleted], [Eor_Id]) INCLUDE ([Corp_Name], [Fed_Id], [Eor_Loan_Out_Corp_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Loan_Out_Corp_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Loan_Out_Corp]
ON [CapsPay].[Eo_Eor_Loan_Out_Corp]
AFTER UPDATE
AS
  BEGIN

INSERT INTO HIST.Eo_Eor_Loan_Out_Corp
(
Eor_Loan_Out_Corp_Id,
Eor_Id,
Corp_Name,
Fed_Id,
Addr_Line_1,
Addr_Line_2,
City,
State,
Zip,
Country,
Is_Active,
Is_Deleted,
Update_Count,
Updated_On,
Updated_By,
Is_Same_As_Permanent_Address,
Is_Same_As_Mailing_Address,
Last_Payroll_Input_Id,
Phone1,
Phone2,
Is_W9_Received,
Last_W9_Verified_Date,
Is_LOI_Received,
LOI_Received_Date,
LOI_Expiry_Date,
LOI_Updated_By,
LOI_Updated_On,
Corporation_Type_Id,
Loan_Out_Submitted_Date
)
SELECT dd.Eor_Loan_Out_Corp_Id,
dd.Eor_Id,
dd.Corp_Name,
dd.Fed_Id,
dd.Addr_Line_1,
dd.Addr_Line_2,
dd.City,
dd.State,
dd.Zip,
dd.Country,
dd.Is_Active,
dd.Is_Deleted,
dd.Update_Count,
dd.Updated_On,
dd.Updated_By,
dd.Is_Same_As_Permanent_Address,
dd.Is_Same_As_Mailing_Address,
dd.Last_Payroll_Input_Id,
dd.Phone1,
dd.Phone2,
dd.Is_W9_Received,
dd.Last_W9_Verified_Date,
dd.Is_LOI_Received,
dd.LOI_Received_Date,
dd.LOI_Expiry_Date,
dd.LOI_Updated_By,
dd.LOI_Updated_On,
dd.Corporation_Type_Id,
dd.Loan_Out_Submitted_Date
	FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Loan_Out_Corp_Id = dd.Eor_Loan_Out_Corp_Id
    WHERE (ISNULL(dd.Eor_Loan_Out_Corp_Id,0)					!=ISNULL(dd.Eor_Loan_Out_Corp_Id,0)
	OR ISNULL(id.Eor_Id,0)									    !=ISNULL(id.Eor_Id,0)
    OR ISNULL(id.Corp_Name,'')								    !=ISNULL(id.Corp_Name,'')
    OR ISNULL(id.Fed_Id,'')								        !=ISNULL(id.Fed_Id,'')
    OR ISNULL(id.Addr_Line_1,'')								!=ISNULL(id.Addr_Line_1,'')
    OR ISNULL(id.Addr_Line_2,'')						        !=ISNULL(id.Addr_Line_2,'')
    OR ISNULL(id.City,'')								        !=ISNULL(id.City,'')
    OR ISNULL(id.State,'')								        !=ISNULL(id.State,'')	
    OR ISNULL(id.Zip,'')								        !=ISNULL(id.Zip,'')	
    OR ISNULL(id.Country,'')									!=ISNULL(id.Country,'')	
    OR ISNULL(id.Is_Active,0)								    !=ISNULL(id.Is_Active,0)	
    OR ISNULL(id.Is_Deleted,0)								    !=ISNULL(id.Is_Deleted,0)
    OR ISNULL(id.Update_Count,0)							    !=ISNULL(id.Update_Count,0)
    OR ISNULL(id.Updated_On,'')						            !=ISNULL(id.Updated_On,'')	
    OR ISNULL(id.Updated_By,0)				                    !=ISNULL(id.Updated_By,0)	
    OR ISNULL(id.Is_Same_As_Permanent_Address,0)				!=ISNULL(id.Is_Same_As_Permanent_Address,0)
    OR ISNULL(id.Is_Same_As_Mailing_Address,0)					!= ISNULL(id.Is_Same_As_Mailing_Address,0)
    OR ISNULL(id.Last_Payroll_Input_Id,0)					    !=ISNULL(id.Last_Payroll_Input_Id,0)
    OR ISNULL(id.Phone1,'')					                  !=ISNULL(id.Phone1,'')
    OR ISNULL(id.Phone2,'')					                   !=ISNULL(id.Phone2,'')
    OR ISNULL(id.Is_W9_Received,0)					           !=ISNULL(id.Is_W9_Received,0)
    OR ISNULL(id.Last_W9_Verified_Date,'')					    !=ISNULL(id.Last_W9_Verified_Date,'')
    OR ISNULL(id.Is_LOI_Received,0)					            !=ISNULL(id.Is_LOI_Received,0)
    OR ISNULL(id.LOI_Received_Date,'')					       !=ISNULL(id.LOI_Received_Date,'')
    OR ISNULL(id.LOI_Expiry_Date,'')					        !=ISNULL(id.LOI_Expiry_Date,'')
    OR ISNULL(id.LOI_Updated_By,0)					    		!=ISNULL(id.LOI_Updated_By,0)
    OR ISNULL(id.LOI_Updated_On,'')					    		!=ISNULL(id.LOI_Updated_On,'')
    OR ISNULL(id.Corporation_Type_Id,'')					    !=ISNULL(id.Corporation_Type_Id,'')
    OR ISNULL(id.Loan_Out_Submitted_Date,'')					!=ISNULL(id.Loan_Out_Submitted_Date,'')
    )
    
END;