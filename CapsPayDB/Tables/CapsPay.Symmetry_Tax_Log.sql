CREATE TABLE CapsPay.Symmetry_Tax_Log
(
Tax_Log_Id			BIGINT IDENTITY(1,1),
Invoice_Group_Id	BIGINT NOT null,
Eor_Employee_Id     INT NOT NULL,
Log_Msg				VARCHAR(MAX) NOT NULL,
Created_On          DATETIME,
Created_By			INT
)ON [PRIMARY]
GO
ALTER TABLE  CapsPay.Symmetry_Tax_Log 
ADD CONSTRAINT [PK_Symmetry_Tax_Log_Id] PRIMARY KEY CLUSTERED  ([Tax_Log_Id]) ON [PRIMARY]
GO