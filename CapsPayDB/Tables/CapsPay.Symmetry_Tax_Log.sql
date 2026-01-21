CREATE TABLE [CapsPay].[Symmetry_Tax_Log]
(
Symmetry_Tax_Log_Id	 BIGINT	NOT NULL IDENTITY(1,1),
Invoice_Group_Id	 BIGINT	NOT NULL CONSTRAINT [DF_Symmetry_Tax_Log_Invoice_Group_Id] DEFAULT ((0)),
Eor_Employee_Id		 INT	NOT NULL CONSTRAINT [DF_Symmetry_Tax_Log_Eor_Employee_Id] DEFAULT ((0)),
Log_Msg				 VARCHAR(MAX) NOT NULL,
Created_On			 DATETIME,
Created_By			 INT
)ON [PRIMARY]
GO
ALTER TABLE  [CapsPay].[Symmetry_Tax_Log]  ADD CONSTRAINT [PK_Symmetry_Tax_Log_Id] PRIMARY KEY CLUSTERED  ([Symmetry_Tax_Log_Id]) ON [PRIMARY]
GO