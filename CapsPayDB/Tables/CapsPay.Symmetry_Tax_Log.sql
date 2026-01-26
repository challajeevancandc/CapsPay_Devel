CREATE TABLE [CapsPay].[Symmetry_Tax_Log]
(
Symmetry_Tax_Log_Id	 BIGINT	NOT NULL IDENTITY(1,1),
Timecard_Header_Id   BIGINT	NOT NULL,
Invoice_Group_Id	 BIGINT	NULL,
Eor_Employee_Id		 INT	NULL,
Log_Msg				 VARCHAR(MAX) NOT NULL,
Created_On			 DATETIME,
Created_By			 INT
)ON [PRIMARY]
GO
ALTER TABLE  [CapsPay].[Symmetry_Tax_Log]  ADD CONSTRAINT [PK_Symmetry_Tax_Log_Id] PRIMARY KEY CLUSTERED  ([Symmetry_Tax_Log_Id]) ON [PRIMARY]
GO