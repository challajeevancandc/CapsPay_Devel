CREATE TABLE CapsPay.External_App_Properties
(
    External_App_Property_Id SMALLINT NOT NULL IDENTITY(1, 1)NOT FOR REPLICATION,
    External_App_Name VARCHAR(10),
	External_App_Id SMALLINT,
    Property_Name VARCHAR(50),
    Property_Value VARCHAR(MAX),
    Is_Deleted BIT NOT NULL
        CONSTRAINT [DF_External_App_Properties_Is_Deleted]
            DEFAULT ((0)),
    Requested_By VARCHAR(100),

    --Valid_From DATETIME2(7) GENERATED ALWAYS AS ROW START NOT NULL,
    --Valid_To DATETIME2(7) GENERATED ALWAYS AS ROW END NOT NULL,
	Expiry_Date_Time DATETIME,
    User_Id BIGINT NULL,
	Update_Count INT 
        CONSTRAINT [PK_External_App_Properties]
        PRIMARY KEY CLUSTERED (External_App_Property_Id ASC)
        WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
              ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
             ) ON [PRIMARY],
    --PERIOD FOR SYSTEM_TIME([Valid_From], [Valid_To])
) ON [PRIMARY]

--WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = [HIST].[External_App_Properties]));
--GO
CREATE NONCLUSTERED INDEX [IX_External_App_Properties_External_App_Name_External_App_ID_Is_Deleted] ON [CapsPay].[External_App_Properties]([External_App_Name],[External_App_Id],[Is_Deleted]) INCLUDE ([Property_Value])
GO
