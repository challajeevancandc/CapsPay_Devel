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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_External_App_Properties]
ON [CapsPay].[External_App_Properties]
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.External_App_Properties
    (
        External_App_Property_Id,
        External_App_Name,
        External_App_Id,
        Property_Name,
        Property_Value,
        Is_Deleted,
        Requested_By,
        Expiry_Date_Time,
        Update_Count,
        User_Id
    )
    SELECT dd.External_App_Property_Id,
           dd.External_App_Name,
           dd.External_App_Id,
           dd.Property_Name,
           dd.Property_Value,
           dd.Is_Deleted,
           dd.Requested_By,
           dd.Expiry_Date_Time,
           dd.Update_Count,
           dd.User_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.External_App_Property_Id = dd.External_App_Property_Id
    WHERE (
              ISNULL(id.External_App_Name, '') != ISNULL(dd.External_App_Name, '')
              OR ISNULL(id.External_App_Id, 0) != ISNULL(dd.External_App_Id, 0)
              OR ISNULL(id.Property_Name, '') != ISNULL(dd.Property_Name, '')
              OR ISNULL(id.Property_Value, '') != ISNULL(dd.Property_Value, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Requested_By, '') != ISNULL(dd.Requested_By, '')
              OR ISNULL(id.Expiry_Date_Time, '') != ISNULL(dd.Expiry_Date_Time, '')
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.User_Id, 0) != ISNULL(dd.User_Id, 0)
          );
END;
GO