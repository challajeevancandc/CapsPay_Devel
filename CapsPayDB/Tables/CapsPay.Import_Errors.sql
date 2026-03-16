SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE TABLE CapsPay.Import_Errors
    (
        Import_Error_Id BIGINT       IDENTITY(1, 1),
        Source_Id       VARCHAR(200) NOT NULL,
        Source_Type     VARCHAR(50)  NOT NULL,
        File_Input_Id   BIGINT       NULL,
        Severity        VARCHAR(5)   NOT NULL,
        Msg             VARCHAR(MAX) NOT NULL,
        Is_Resolved     BIT          NOT NULL CONSTRAINT DF_Import_Errors_Is_Resolved DEFAULT ((0)),
        Is_Deleted      BIT          NOT NULL CONSTRAINT DF_Import_Errors_Is_Deleted DEFAULT ((0)),
        Created_On      DATETIME     NOT NULL CONSTRAINT DF_Import_Errors_Created_On DEFAULT ((GETDATE())),
        Created_By      INT          NOT NULL,
        Updated_On      DATETIME	 NULL,
        Updated_By      INT			 NULL,
		Update_Count	INT			 NULL,
        CONSTRAINT PK_Import_Errors
            PRIMARY KEY (Import_Error_Id) ON [PRIMARY]
    ) ON [PRIMARY];
	
GO
CREATE INDEX IX_Import_Errors_Source_Id_Source_Type_Msg_Is_Deleted ON CapsPay.Import_Errors(Source_Id,Source_Type,Is_Deleted) INCLUDE(Is_Resolved,Import_Error_Id,Updated_On,Created_On,Severity,Msg)
GO